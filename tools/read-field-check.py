"""Read one character save offline. Never load Lua or export private fields."""
import json
import re
import stat
import sys
from pathlib import Path


LIMIT = 8 * 1024 * 1024
SITES = {"AB": 5, "DS": 5, "AV": 21, "WSG": 17}
ACCESS = ("ready", "character", "realm", "region", "faction", "transport",
          "chat locked", "roster", "clock", "unavailable")
PHASES = ("unknown", "preparing", "waiting", "live", "ending", "complete")
RESULTS = ("loss", "win", "draw")
USAGE = "Usage: python -B tools/read-field-check.py <character iPeel.lua>"


def require(ok):
    if not ok:
        raise ValueError()


# Only the serializer's inert scalar and table notation. Reject calls,
# operators, extra assignments, expressions and ambiguous duplicate keys.
TOKEN = re.compile(rb'''[ \t\r\n]+|--(?!\[(?:=*)\[)[^\r\n]*|[{}\[\],=;]'''
                   rb'''|[A-Za-z_][A-Za-z_0-9]*|-?[0-9]+(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?'''
                   rb'''|"[^"\\\r\n\x00]*(?:\\(?:[abfnrtv"'\\]|\r?\n|[0-9]{1,3})[^"\\\r\n\x00]*)*"''')


def tokens(data):
    start = 3 if data.startswith(b"\xef\xbb\xbf") else 0
    while start < len(data):
        match = TOKEN.match(data, start)
        require(match)
        start = match.end()
        word = match[0]
        if not (word.isspace() or word.startswith(b"--")):
            yield word
    yield b""


def parse(data):
    """Validate the whole document, retaining only PingfistDB.phone.fieldCheck."""
    stream = tokens(data)
    token = next(stream)

    def take(expected=None):
        nonlocal token
        require(token and (expected is None or token == expected))
        old, token = token, next(stream)
        return old

    def value(route, depth):
        require(depth <= 32)
        if token != b"{":
            require(not route)
            word = take()
            if word in (b"true", b"false", b"nil"):
                return {b"true": True, b"false": False, b"nil": None}[word]
            if word.startswith(b'"'):
                return word[1:-1].decode("ascii") if route == () else None
            require(word[0] in b"0123456789-")
            if route == ():
                require(word.isdigit() and len(word) <= 8)
                return int(word)
            return None
        take()
        seen, result, index = set(), {}, 0
        while token != b"}":
            require(len(seen) < 10000)
            if token == b"[":
                take()
                key = take()
                if key.startswith(b'"'):
                    require(b"\\" not in key)
                    key = key[1:-1]
                else:
                    require(key.isdigit() and len(key) <= 16)
                    key = int(key)
                take(b"]")
                take(b"=")
            elif token and (token[:1].isalpha() or token.startswith(b"_")) and token not in (b"true", b"false", b"nil"):
                key = take()
                take(b"=")
            else:
                index += 1
                key = index
            require(key not in seen)
            seen.add(key)
            child = route if not route else route[1:] if key == route[0] else None
            item = value(child, depth + 1)
            if child is not None:
                result[key] = item
            if token != b"}":
                require(take() in (b",", b";"))
        take()
        return result

    take(b"PingfistDB")
    take(b"=")
    root = value((b"phone", b"fieldCheck"), 0)
    if token == b";":
        take()
    require(token == b"")
    return root.get(b"phone", {}).get(b"fieldCheck")


def number(row, key, high=99999999):
    x = row.get(key.encode())
    require(x is None or type(x) is int and 0 <= x <= high)
    return x


def flag(row, key):
    x = row.get(key.encode())
    require(x is None or type(x) is bool)
    return x


def counters(row):
    return {key: number(row, key, 65535) for key in ("sends", "declined", "received", "deaths")}


def rank(row):
    if row is not None:
        require(type(row) is dict)
        return {"level": number(row, "level", 14), "remaining": number(row, "remaining"),
                "week": number(row, "week"), "capped": flag(row, "capped")}


def summary(t):
    require(type(t) is dict)
    state = t[b"state"]
    if state == "armed":
        require(len(t) == 1)
        return {"state": "armed", "sample_count": 0}
    require(state in ("done", "left", "recording"))
    code, rows = t[b"code"], t[b"samples"]
    require(code in SITES and type(rows) is dict and len(rows) <= 180)
    require(set(rows) == set(range(1, len(rows) + 1)))
    version = t.get(b"version")
    require(version is None or re.fullmatch(r"\d{1,3}\.\d{1,3}\.\d{1,3}(?:-(?:beta|alpha|rc)\.\d{1,3})?", version))
    elapsed = number(t, "elapsed")
    require(elapsed is not None)
    access = number(t, "identity", 9)
    finished = flag(t, "finished")
    result = number(t, "result", 2)
    require(state != "done" or finished)
    require(result is None or finished)
    out = {"state": state, "field": code, "version": version, "build": number(t, "build"),
           "elapsed": elapsed, "sample_count": len(rows), "truncated": bool(flag(t, "truncated")),
           "incomplete": bool(flag(t, "incomplete")), "finished": bool(finished),
           "access": ACCESS[access] if access is not None else None,
           "result": RESULTS[result] if result is not None else None, "bonus": flag(t, "bonus"),
           "entry": rank(t.get(b"entry")), "exit": rank(t.get(b"exit")), "counters": counters(t),
           "scoreboard": {k: number(t, k) for k in ("k", "d", "hk", "honor", "rp", "rep", "seconds")}}
    phases, pickups, changes, team, previous = [], [0, 0], 0, 0, None
    peaks = dict.fromkeys(("ko", "life", "events", "score", "stat", "effects"))
    first = last = None
    for i in range(1, len(rows) + 1):
        row = rows[i]
        require(type(row) is dict)
        at, phase, mask = number(row, "at"), number(row, "phase", 5), number(row, "pickups", 3)
        require(at is not None and (last is None or last <= at) and at <= elapsed)
        if first is None:
            first = at
        last = at
        require(mask is not None and flag(row, "team") is not None)
        team += int(row[b"team"])
        counters(row)
        label = PHASES[phase or 0]
        if not phases or phases[-1] != label:
            phases.append(label)
        control = row[b"control"]
        require(len(control) == SITES[code] and re.fullmatch("[AHNC?]+", control))
        changes += int(previous is not None and previous != control)
        previous = control
        for j in range(2):
            pickups[j] += int(bool(mask & (1 << j)))
        for key in peaks:
            n = number(row, key)
            if n is not None and (peaks[key] is None or n > peaks[key]):
                peaks[key] = n
    out["samples"] = {"first": first, "last": last, "phases": phases, "team_known": team,
                      "control_changes": changes, "peaks": peaks,
                      "berserking_active": pickups[0], "regen_active": pickups[1]}
    return out


def read(argument):
    p = Path(argument)
    require(p.name.casefold() == "ipeel.lua" and not argument.replace("\\", "/").startswith("//"))
    info = p.lstat()
    require(stat.S_ISREG(info.st_mode) and not (getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT))
    require(0 < info.st_size <= LIMIT)
    with p.open("rb") as stream:
        data = stream.read(LIMIT + 1)
    require(len(data) == info.st_size)
    return parse(data)


def main(args):
    if args in (["-h"], ["--help"]):
        print(USAGE)
        return 0
    if len(args) != 1:
        print(USAGE, file=sys.stderr)
        return 2
    try:
        check = read(args[0])
        if check is None:
            print("No saved field check.", file=sys.stderr)
            return 1
        report = summary(check)
    except OSError:
        print("Cannot read the character save.", file=sys.stderr)
        return 2
    except (ValueError, TypeError, KeyError, OverflowError, RecursionError, StopIteration):
        print("Invalid or unsupported character save.", file=sys.stderr)
        return 2
    print(json.dumps(report, indent=2, sort_keys=True, allow_nan=False))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
