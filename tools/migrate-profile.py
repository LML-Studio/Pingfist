"""Copy Pingfist saves to missing iPeel slots. Preview by default, Windows writes only."""
import argparse
import csv
import hashlib
import json
import os
import re
import secrets
import stat
import subprocess
import sys
from pathlib import Path

RECEIPTS = Path.home() / ".ipeel-migrations"


class Refused(Exception):
    """Messages must not include file contents, paths or player identifiers."""


def require(ok, message):
    if not ok:
        raise Refused(message)


def processes():
    require(os.name == "nt", "Writes require a Windows process check.")
    tool = Path(os.environ["SystemRoot"]) / "System32" / "tasklist.exe"
    result = subprocess.run([str(tool), "/FO", "CSV", "/NH"], capture_output=True, check=True,
                            creationflags=subprocess.CREATE_NO_WINDOW, timeout=15)
    rows = [row for row in csv.reader(result.stdout.decode("oem", "replace").splitlines(), strict=True) if row]
    require(rows and all(len(row) == 5 and row[1].isdigit() for row in rows),
            "Could not verify running processes.")
    return [row[0].casefold() for row in rows]


def closed():
    require(not any(name.startswith("wow") and name.endswith(".exe") for name in processes()),
            "Close all World of Warcraft clients before changing profiles.")


def inspect(path):
    try:
        info = path.lstat()
    except FileNotFoundError:
        return None
    require(not stat.S_ISLNK(info.st_mode) and
            not (getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT),
            "Linked or redirected paths are not supported.")
    return info


def directory(path):
    info = inspect(path)
    require(info and stat.S_ISDIR(info.st_mode), "Expected a local Forever directory.")
    return path


def folders(parent):
    for path in sorted(parent.iterdir()):
        info = inspect(path)
        if info and stat.S_ISDIR(info.st_mode):
            yield path


def scope(client):
    root = Path(os.path.abspath(client))
    require(root.name.casefold() == "_forever_" and directory(root).resolve(strict=True) == root,
            "Select the real _forever_ client folder.")
    return directory(directory(root / "WTF") / "Account")


def sources(base):
    for account in folders(base):
        yield account / "SavedVariables" / "Pingfist.lua", b"PingfistWelcomeDB"
        for realm in folders(account):
            if realm.name.casefold() != "savedvariables":
                for character in folders(realm):
                    yield character / "SavedVariables" / "Pingfist.lua", b"PingfistDB"


def fingerprint(path):
    info = inspect(path)
    if info is None:
        return None
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and info.st_ino,
            "Expected an ordinary unshared save file.")
    def identity(item):
        return [item.st_dev, item.st_ino, item.st_size, item.st_mtime_ns]
    data = path.read_bytes()
    after = inspect(path)
    require(after and identity(after) == identity(info), "A profile changed while being read.")
    return [*identity(info), hashlib.sha256(data).hexdigest()]


def check_parent(base, source):
    folder = source.parent
    require(directory(folder).resolve(strict=True) == folder and folder.is_relative_to(base),
            "Profile directory changed.")


def key(source):
    return hashlib.sha256(os.fsencode(os.path.normcase(source))).hexdigest()


def scan(base):
    entries = {}
    for source, variable in sources(base):
        if inspect(source.parent) is None:
            continue
        check_parent(base, source)
        original = fingerprint(source)
        if original is None:
            continue
        # Scope check only. The Lua bytes are never evaluated or rewritten.
        require(re.search(rb"(?m)^(?:\xef\xbb\xbf)?[ \t]*" + variable + rb"[ \t]*=", source.read_bytes()),
                "Unexpected account or character variable. Review the source locally.")
        dest = source.with_name("iPeel.lua")
        entries[key(source)] = (source, original, dest, fingerprint(dest))
    return entries


def exclusive(path, data):
    with path.open("xb") as stream:
        stream.write(data)
        stream.flush()
        os.fsync(stream.fileno())
    require(path.read_bytes() == data, "Readback failed.")


def publish(temp, dest):
    # Windows rename refuses an existing destination. The test suite also
    # exercises the same no-replace property on POSIX with synthetic files.
    if os.name == "nt":
        os.rename(temp, dest)
    else:
        os.link(temp, dest)
        temp.unlink()


def journal(base, token, create):
    require(re.fullmatch("[0-9a-f]{16}", token), "Invalid recovery code.")
    require(not RECEIPTS.is_relative_to(base.parents[1]), "Receipt folder must be outside WoW.")
    if create:
        RECEIPTS.mkdir(exist_ok=True, mode=0o700)
    path = directory(RECEIPTS) / token
    if create:
        path.mkdir(mode=0o700)
    return directory(path)


def apply(base, pending):
    token = secrets.token_hex(8)
    closed()
    log = journal(base, token, True)
    print(f"Recovery code {token}", flush=True)
    for source, original, dest, _ in pending:
        closed()
        check_parent(base, source)
        require(fingerprint(source) == original and inspect(dest) is None, "Profile drift. Copy stopped.")
        temp = dest.with_name(f".iPeel-{token}.tmp")
        data = source.read_bytes()
        require(hashlib.sha256(data).hexdigest() == original[-1], "Source changed before copy.")
        exclusive(temp, data)
        staged = fingerprint(temp)
        # Save identity before the atomic rename so interrupted runs can
        # recover their own files without touching an earlier installation.
        record = {"original": original, "copy": staged}
        exclusive(log / (key(source) + ".json"), json.dumps(record).encode("ascii"))
        closed()
        check_parent(base, source)
        require(fingerprint(source) == original and fingerprint(temp) == staged,
                "Profile drift. Copy stopped.")
        publish(temp, dest)
        require(fingerprint(dest) == staged and fingerprint(source) == original and
                dest.read_bytes() == data, "Verification failed. Keep the client closed.")
    print(f"Verified {len(pending)} new copies. Original saves retained.")


def recover(base, entries, token):
    closed()
    log = journal(base, token, False)
    plan = []
    for record in sorted(log.glob("*.json")):
        require(fingerprint(record) and record.stem in entries, "Missing original. Recovery stopped.")
        source, original, dest, current = entries[record.stem]
        saved = json.loads(record.read_bytes())
        require(original == saved["original"], "Original changed. Recovery stopped.")
        temp = dest.with_name(f".iPeel-{token}.tmp")
        for candidate, state in ((dest, current), (temp, fingerprint(temp))):
            if state is None:
                continue
            require(state == saved["copy"] and state[-1] == original[-1],
                    "New or changed iPeel data found. Recovery stopped.")
            plan.append((source, original, candidate, state))
    for source, original, candidate, state in plan:
        closed()
        check_parent(base, source)
        require(fingerprint(source) == original and fingerprint(candidate) == state and
                source.read_bytes() == candidate.read_bytes(), "Profile drift. Recovery stopped.")
        # The original Pingfist file remains byte-for-byte identical.
        candidate.unlink()
        require(inspect(candidate) is None and fingerprint(source) == original, "Recovery readback failed.")
    print(f"Recovered {len(plan)} copies. Original saves retained.")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("client", help="Path to the _forever_ directory")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--dry-run", action="store_true", help="Preview only (default)")
    modes.add_argument("--apply", action="store_true", help="Copy missing profiles with WoW closed")
    modes.add_argument("--recover", metavar="CODE", help="Undo unchanged copies from one run with WoW closed")
    args = parser.parse_args(argv)
    try:
        base = scope(args.client)
        entries = scan(base)
        if args.recover is not None:
            recover(base, entries, args.recover)
            return 0
        pending = [entry for entry in entries.values() if entry[3] is None]
        conflicts = sum(current is not None and original[-1] != current[-1]
                        for _, original, _, current in entries.values())
        print(f"Found {len(entries)} sources, {len(pending)} missing copies, {conflicts} conflicts.")
        require(not conflicts, "Existing iPeel profiles differ. No files copied.")
        if args.apply and pending:
            apply(base, pending)
        elif not args.apply:
            print("Preview only. No files changed.")
        return 0
    except Refused as exc:
        print(f"Stopped. {exc}", file=sys.stderr)
    except (OSError, ValueError, TypeError, KeyError, csv.Error, subprocess.SubprocessError):
        print("Stopped. Check local access and the process list. Keep WoW closed for recovery.", file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
