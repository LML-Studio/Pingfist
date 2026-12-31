"""Projection helpers for the original iPeel street atlas artwork.

Read the same settlement catalogue and zone rectangles as the Lua UI.
Only the two mainlands are on this sheet. No raw client files required.
"""
import argparse
import csv
import math
import re
from pathlib import Path


def world(worldID, north, west):
    """Convert north/west yards into right/down coordinates on a 1024 sheet."""
    origin_x, origin_y = {0: (693, 291), 1: (186, 503)}[worldID]
    return origin_x - west / 25, origin_y - north / 25


apps = Path(__file__).resolve().parents[1] / "iPeel" / "Apps"
data = (apps / "WorldMapData.lua").read_text(encoding="utf-8")
routes = (apps / "ExtrasRoutes.lua").read_text(encoding="utf-8")
bounds = {
    int(map_id): tuple(map(float, values.split(",")[:4]))
    for map_id, values in re.findall(r"\[(\d+)\]=\{([-\d.,]+)\}, --", data)
}


def zone(map_id, x, y):
    """Project fractional UI map coordinates."""
    left, top, width, height = bounds[map_id]
    return left + width * x, top + height * y


places = {
    name: zone(int(map_id), float(x), float(y))
    for name, map_id, x, y in re.findall(
        r'\["([^"]+)"\]=\{map=(\d+),x=([.\d]+),y=([.\d]+),kind=', routes + data
    )
    if int(map_id) in bounds
}


def loc(name):
    """Get an atlas place by its exact English name."""
    return places[name]


def check():
    """Independently compare the atlas with the existing flight planner."""
    assert len(bounds) == 49
    assert all(0 < x < 1024 and 0 < y < 1024 for x, y in places.values())
    airports = re.findall(
        r'label="([^"]+)", world=(\d+), north=([.\d-]+), west=([.\d-]+)', routes
    )
    assert airports
    errors = []
    for label, world_id, north, west in airports:
        name = "Feathermoon Stronghold" if label == "Feathermoon" else label
        distance = math.dist(world(int(world_id), float(north), float(west)), loc(name)) * 25
        # The settlement or zone centre need not be the flight master.
        limit = 500 if name in ("Stormwind", "Moonglade") else 200
        if distance > limit:
            errors.append((name, distance))
    assert not errors, errors
    print(f"Checked {len(bounds)} UI maps, {len(places)} places, {len(airports)} flight nodes")


def verify_assignments(path):
    """Optional local check against a same-build UiMapAssignment CSV export."""
    found = set()
    with path.open(encoding="utf-8-sig", newline="") as source:
        for row in csv.DictReader(source):
            map_id = int(row["UiMapID"])
            if map_id not in bounds:
                continue
            assert map_id not in found, map_id
            found.add(map_id)
            assert [float(row[f"Ui{key}[{i}]"]) for key in ("Min", "Max") for i in (0, 1)] == [0, 0, 1, 1]
            world_id = int(row["MapID"])
            for edge, offset in ((0, 3), (1, 0)):
                north, west = (float(row[f"Region[{i}]"]) for i in (offset, offset + 1))
                error = math.dist(world(world_id, north, west), zone(map_id, edge, edge))
                assert error < .0002, (map_id, edge, error)
    assert found == set(bounds), set(bounds) - found
    print(f"Verified both corners of {len(found)} zone and city rectangles")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--assignments", type=Path, help="optional local UiMapAssignment.csv")
    args = parser.parse_args()
    if args.check or args.assignments:
        check()
        if args.assignments:
            verify_assignments(args.assignments)
    else:
        for name, (u, v) in sorted(places.items()):
            print(f"{name:<28} {u:7.2f} {v:7.2f}")
