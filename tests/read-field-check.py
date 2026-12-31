"""Synthetic saves only. Run from the repository root with python -B."""
import json
import subprocess
import sys
import tempfile
from pathlib import Path


CHECK = r'''{
    ["state"] = "done", ["finished"] = true, ["result"] = 1,
    ["code"] = "AB", ["build"] = 71139, ["version"] = "0.9.0-beta.2",
    ["identity"] = 4, ["elapsed"] = 90, k = 7, d = 2, rp = 125,
    entry = {level = 3, remaining = 425, week = 500, capped = false},
    exit = {level = 3, remaining = 300}, sends = 2, declined = 1, received = 8,
    ["samples"] = {
        {at=0, phase=1, team=false, ko=0, pickups=0, control="?????"}, -- [1]
        {at=40, phase=3, team=true, ko=7, life=4, pickups=3, control="AANHC"},
        [3]={at=90, phase=5, team=true, ko=7, life=0, pickups=2, control="AANHC"},
    },
    ["chat"] = "PrivateName",
}'''
DOC = r'''PingfistDB = {
    -- ["fieldCheck"] = {state = "armed"}
    ["private"] = "PrivateName \"fieldCheck\" } os.execute()",
    x = -0.00813, y=4.999e-06, fieldCheck={state="armed"},
    ["phone"] = {
        ["social"] = {["name"] = "PrivateName"},
        ["fieldCheck"] = %s,
    },
}
'''


def cli(expected, *args):
    run = subprocess.run([sys.executable, "-B", "tools/read-field-check.py", *args],
                         capture_output=True, text=True, timeout=10)
    assert run.returncode == expected, (expected, run.returncode)
    text = run.stdout + run.stderr
    assert not any(leak in text for leak in ("PrivateName", "Traceback", str(folder), "os.execute"))
    if expected:
        assert not run.stdout and run.stderr
    else:
        assert not run.stderr
        return json.loads(run.stdout)


with tempfile.TemporaryDirectory(prefix="PrivateName") as temp:
    folder = Path(temp)
    save = folder / "iPeel.lua"

    def run(doc, expected=0):
        data = b"\xef\xbb\xbf" + doc.encode()
        save.write_bytes(data)
        out = cli(expected, save)
        assert save.read_bytes() == data
        return out

    cli(2)
    cli(2, save)
    cli(2, folder / "PrivateName.lua")
    run("PingfistDB={}", 1)
    assert run(DOC % '{state="armed"}') == {"state": "armed", "sample_count": 0}
    out = run(DOC % CHECK)
    assert out["build"] == 71139 and out["result"] == "win" and out["access"] == "faction"
    assert out["entry"]["remaining"] - out["exit"]["remaining"] == out["scoreboard"]["rp"]
    assert out["sample_count"] == 3 and out["samples"]["team_known"] == 2
    assert out["samples"]["control_changes"] == 1
    assert out["samples"]["peaks"]["life"] == 4 and out["samples"]["peaks"]["events"] is None
    assert out["samples"]["berserking_active"] == 1 and out["samples"]["regen_active"] == 2
    assert out["counters"]["declined"] == 1
    # Earlier peaks are independent of the final card, including after the
    # meter is cleared. A reported zero must still survive as an integer.
    missing = CHECK.replace("k = 7, ", "").replace("phase=5, team=true, ko=7", "phase=5, team=true")
    out = run(DOC % missing)
    assert out["scoreboard"]["k"] is None and out["samples"]["peaks"]["ko"] == 7
    assert run(DOC % CHECK.replace("k = 7", "k = 0"))["scoreboard"]["k"] == 0
    assert run(DOC % CHECK.replace('"result"] = 1', '"result"] = 2'))["result"] == "draw"
    assert run(DOC % CHECK.replace('"result"] = 1', '"result"] = 0'))["result"] == "loss"
    part = '{state="left",code="AV",elapsed=1,samples={},incomplete=true,truncated=true}'
    out = run(DOC % part)
    assert out["incomplete"] and out["truncated"] and out["result"] is None
    assert run(DOC % part.replace("left", "recording"))["state"] == "recording"
    for bad in (
        CHECK.replace("at=40", "at=100"), CHECK.replace("at=40", "at=0,at=40"),
        CHECK.replace("AANHC", "PrivateName"), CHECK.replace("team=true", "team=1"),
        CHECK.replace("at=90", "at=false"), CHECK.replace("k = 7", 'k = "PrivateName"'),
        CHECK.replace("0.9.0-beta.2", "PrivateName"), CHECK.replace("71139", "0/0"),
        CHECK.replace('["state"]', '["state"] = "left", state'),
        CHECK.replace("{at=40", "[25]={at=40"), CHECK.replace('= "AB"', '= "PrivateName"'),
        CHECK.replace("pickups=3", "pickups=9"), "{" * 40 + "}" * 40,
        '{}; os.execute("PrivateName")', "loadstring()", '"PrivateName"', CHECK[:-2],
    ):
        run(DOC % bad, 2)
    run((DOC % CHECK) + '\nprint("PrivateName")', 2)
    run((DOC % CHECK) + "\nPingfistDB = {}", 2)
    run((DOC % CHECK).replace("-0.00813", 'dofile("PrivateName")'), 2)
print("PASS offline Field check reader, typed summaries, inert saves, private failures and read-only access")
