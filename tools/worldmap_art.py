"""Draw the iPeel street atlas. Run from the repository root.

    python -B tools/worldmap_art.py
    python -B tools/worldmap_art.py --check

Offline build only. Requires NumPy and OpenCV. The basemap is generated
from paths and numeric locations. All colors denote permanent map features.
The map contains no traffic reports, route guidance or remote imagery.
"""
import argparse
import hashlib
import math
import random
import struct
from pathlib import Path

import cv2
import numpy as np

import worldmap_art_paths as chart
from worldmap_data import loc

OUTPUT = Path(__file__).resolve().parents[1] / "iPeel/Media/WorldMap"
SIZE = 2048
S = SIZE / 1024
cv2.setNumThreads(1)
cv2.setUseOptimized(False)


def color(ink):
    return tuple(bytes.fromhex(ink))


def points(line):
    if isinstance(line, str):
        return np.array([float(n) for n in line.split()]).reshape(-1, 2)
    return np.asarray(line)


def curve(line, loops=2, closed=False):
    """Corner cutting, keeping road junctions fixed."""
    a = points(line)
    for _ in range(loops):
        if closed:
            p, q = a, np.roll(a, -1, axis=0)
        else:
            p, q = a[:-1], a[1:]
        smooth = np.stack((.75*p + .25*q, .25*p + .75*q), axis=1).reshape(-1, 2)
        a = smooth if closed else np.vstack([a[0], smooth, a[-1]])
    return a


def fill(image, poly, ink):
    cv2.fillPoly(image, [np.rint(points(poly)*S).astype(np.int32)], ink)


def stroke(image, line, ink, width, closed=False):
    xy = np.rint(points(line)*S*64).astype(np.int32)
    cv2.polylines(image, [xy], closed, ink, round(width*S), cv2.LINE_AA, 6)


def shoreline():
    """One smooth coastline for both editions. No shaded relief or depth bands."""
    mask = np.zeros((SIZE, SIZE), np.uint8)
    for polys, value in [(chart.COASTS, 255), (chart.LAKES, 0), (chart.ISLES, 255)]:
        for poly in polys:
            fill(mask, curve(poly, 2, True), value)
    for width, line in chart.RIVERS:
        stroke(mask, curve(line), 0, width)
    inside = (mask >= 128).astype(np.uint8)
    distance = cv2.distanceTransform(inside, cv2.DIST_L2, 5) / S
    return inside, distance


# Dusk uses a dimmer print of the same map. A single switch changes the
# entire palette, so roads, ferries and neighborhood geometry stay aligned.
INKS = {
    #                   day       dusk
    "land":           ("e9eaec", "293442"),
    "block":          ("e4e6e8", "313e4f"),
    "building":       ("d9dbdf", "39495b"),
    "civic":          ("f4ebd8", "464444"),
    "park":           ("b8e6c5", "214f48"),
    "garden":         ("c9ebd2", "2b564f"),
    "water":          ("afd7fc", "15263c"),
    "coast":          ("9ec9ec", "274761"),
    "edge":           ("d2d6dc", "1f2937"),
    "lane":           ("ffffff", "4c5e76"),
    "avenue":         ("ffffff", "7c91af"),
    "crossing":       ("ffffff", "435066"),
    "artery_edge":    ("e4b64e", "8a654d"),
    "artery":         ("ffd660", "f7b766"),
    "ship":           ("508ec5", "568cba"),
    "bridge":         ("b6bbc0", "223048"),
}


def palette(night):
    return {key: color(pair[int(night)]) for key, pair in INKS.items()}


CAPITALS = ("Stormwind", "Orgrimmar", "Darnassus", "Undercity", "Thunder Bluff", "Ironforge")
TOWNS = (
    "Aerie Peak", "Astranaar", "Auberdine", "Bloodvenom Post", "Booty Bay",
    "Brackenwall Village", "Camp Mojache", "Camp Taurajo", "Cenarion Hold", "Chillwind Camp",
    "Crossroads", "Darkshire", "Everlook", "Farholde Keep", "Feathermoon Stronghold",
    "Flame Crest", "Freewind Post", "Gadgetzan", "Grom'gol", "Hammerfall", "Kargath",
    "Lakeshire", "Light's Hope Chapel", "Marshal's Refuge", "Menethil Harbor",
    "Morgan's Vigil", "Nethergarde Keep", "Nighthaven", "Nijel's Point",
    "Powderfuse Port", "Ratchet", "Refuge Pointe", "Revantusk Village", "Rog'mar",
    "Rut'theran Village", "Sentinel Hill", "Shadowprey Village", "Southshore",
    "Splintertree Post", "Stonard", "Stonetalon Peak", "Sun Rock Retreat", "Thalanaar",
    "Talonbranch Glade", "Talrendis Point", "Tarren Mill", "The Sepulcher",
    "Thelsamar", "Theramore", "Thorium Point", "Tidegear Coast", "Valormok", "Zoram'gar Outpost",
    "Summit of Eternity", "Tainted Foothills",
)


def disk(image, xy, r, ink):
    center = tuple(np.rint(np.asarray(xy)*S*64).astype(int))
    cv2.circle(image, center, int(S*64*r), ink, -1, cv2.LINE_AA, 6)


def neighborhoods(inside):
    """Divide the chart into districts around real towns and route junctions."""
    anchors = [loc(name) for name in CAPITALS + TOWNS]
    # Fill the longer stretches with smaller neighborhoods. At low zoom they
    # read as flat gray blocks. Local lanes become visible as the player zooms.
    for line in chart.ROADS + chart.TRAILS:
        for xy in points(line)[::2]:
            if np.linalg.norm(np.asarray(anchors) - xy, axis=1).min() > 45:
                anchors.append(xy)
    # A much looser grid in the quiet corners of each continent.
    settled = len(anchors)
    for y in range(75, 953, 48):
        for x in range(72 + y % 37, 953, 48):
            if inside[round(y*S), round(x*S)] and np.linalg.norm(np.asarray(anchors)-(x,y), axis=1).min() > 43:
                anchors.append((x,y))
    diagram = cv2.Subdiv2D((0, 0, SIZE, SIZE))
    ids = [diagram.insert(tuple(map(float, np.array(pos)*S))) for pos in anchors]
    areas, _ = diagram.getVoronoiFacetList(ids)
    return zip(anchors, areas), settled


def blocks(image, inks, inside):
    """Draft a few blocks at a time. Clip side streets to their own district."""
    rng = random.Random(375)
    districts, settled = neighborhoods(inside)
    for index, ((x, y), area) in enumerate(districts):
        urban = index < len(CAPITALS)
        village = index < len(CAPITALS) + len(TOWNS)
        angle = math.radians(rng.choice((-42, -24, -13, -7, 4, 10, 17, 33)))
        a, b = math.cos(angle), math.sin(angle)
        tilt = np.array([[a, b], [-b, a]])
        # Longer blocks alternate with shorter fronts. Use the same seed
        # for each palette and do not bake text or interactive pins into art.
        width, height = (9, 6) if urban else (13, 8) if village else (16, 11)
        radius = 61 if urban else 53 if village else 47
        half = round(radius * S)
        left, top = round(x*S)-half, round(y*S)-half
        tile = np.empty((2*half, 2*half, 3), np.uint8)
        tile[:] = inks["land"]
        mask = np.zeros(tile.shape[:2], np.uint8)
        cv2.fillConvexPoly(mask, np.rint(area - (left,top)).astype(np.int32), 255)
        u, v = np.arange(-6, 7)*width, np.arange(-8, 9)*height
        pts = np.stack(np.meshgrid(u, v), axis=2).astype(float)
        phase = rng.uniform(-2, 2)
        pts[:, :, 0] += np.sin(pts[:, :, 1]/21 + phase)*4
        pts[:, :, 1] += np.cos(pts[:, :, 0]/28 + phase)*3
        pts += np.random.default_rng(index).uniform(-.7, .7, pts.shape)
        pts = pts @ tilt + radius
        for j in range(len(v)-1):
            for i in range(len(u)-1):
                cell = pts[[j,j,j+1,j+1], [i,i+1,i+1,i]]
                center = cell.mean(axis=0)
                if np.linalg.norm(center-radius) > radius*rng.uniform(.75, .96):
                    continue
                tone = rng.random()
                if tone < .05:
                    fill(tile, cell, inks["garden"])
                elif tone < .14:
                    fill(tile, cell, inks["civic"])
                elif tone < .75:
                    fill(tile, cell, inks["block"])
                    if tone < .55:
                        fill(tile, center + .56*(cell-center), inks["building"])
                stroke(tile, cell, inks["lane"], .7, True)
        collectors = (pts[8], pts[:,6]) if index < settled else ()
        for axis in collectors:
            stroke(tile, axis, inks["edge"], 1.65)
            stroke(tile, axis, inks["avenue"], 1)
        if index >= settled:
            cv2.addWeighted(tile, .68, np.full_like(tile, inks["land"]), .32, 0, dst=tile)
        image_view = image[top:top+2*half, left:left+2*half]
        cv2.copyTo(tile, mask, image_view)


def print_sheet(inside, night):
    inks = palette(night)
    image = np.empty((SIZE, SIZE, 3), np.uint8)
    image[:] = inks["land"]
    blocks(image, inks, inside)
    for i, park in enumerate(chart.PARKS):
        outline = points(park)
        paint = inks["garden" if i % 3 == 1 else "park"]
        fill(image, outline, paint)
        stroke(image, outline, paint, 1, True)
        if i%3 == 0:
            stroke(image, curve([outline[0], outline.mean(axis=0)+(2,-2), outline[len(outline)//2]]),
                   inks["garden"], .65)
    # Keep the coastline and waterways clean, even at a neighborhood edge.
    alpha = cv2.GaussianBlur(inside*255, (5,5), .85)
    image[alpha == 0] = inks["water"]
    shore = (alpha > 0) & (alpha < 255)
    a = alpha[shore, None] / 255
    image[shore] = a*image[shore] + (1-a)*inks["coast"]
    ports(image, inks)
    routes(image, inks)
    return image


def ports(image, inks):
    """Draw diagrammatic civic layouts, fitted to the six city map extents."""
    plaza, masonry = inks["civic"], inks["edge"]
    street, water = inks["avenue"], inks["water"]

    def road(line, width=1, ink=street):
        stroke(image, line, masonry, width+1.2)
        stroke(image, line, ink, width)

    def ring(x, y, rx, ry, step=32):
        a = np.arange(step)*math.tau/step
        return np.stack((x + rx*np.cos(a), y + ry*np.sin(a)), axis=1)

    # The canal district, harbour, bridges and Keep of Stormwind.
    for poly in (
        "647 627 655 621 664 627 656 636 647 635", "658 621 667 616 676 622 667 630",
        "643 632 652 634 655 640 650 646 641 641", "663 632 669 628 678 635 671 641",
        "652 647 661 635 671 642 664 650", "670 623 681 619 687 625 680 632",
    ):
        fill(image, poly, plaza)
        stroke(image, poly, masonry, 1, True)
    road("640 630 654 634 664 625 675 634", 2, water)
    road("654 634 663 641 659 647", 1.5, water)
    road("648 624 652 628 657 628 664 636 672 631 679 625")
    road("644 636 651 639 662 632 671 636 668 645 661 644 657 640 664 636")
    road("655 628 663 621 670 624 666 629")
    road("639 615 647 622 638 626 645 632 639 636 645 641")
    # Forge ring and subterranean concentric canal.
    for name, rx, ry, spokes, core in (("Ironforge", 14, 9, 8, plaza), ("Undercity", 15, 10, 4, water)):
        x, y = loc(name)
        shape = ring(x, y, rx, ry, 12)
        fill(image, shape, plaza)
        stroke(image, shape, masonry, 2, True)
        stroke(image, shape, street, .5, True)
        for p in ring(x, y, rx*.94, ry*.94, spokes):
            road([(x,y), p], .5)
        stroke(image, ring(x, y, rx*.65, ry*.65), core, 2, True)
        stroke(image, ring(x, y, rx*.57, ry*.57), street, 1, True)
        disk(image, (x,y), 2.5, masonry)
        disk(image, (x,y), 1.4, street)
    # Four mesas connected by narrow walkways.
    for x, y, r in ((176, 548, 4.5), (191, 544, 4.5), (196, 557, 5), (185, 551, 7)):
        disk(image, (x,y), r+1, masonry)
        disk(image, (x,y), r, plaza)
        stroke(image, ring(x, y, r*.66, r*.66), street, .5, True)
        road([(x,y),(185,551)], .5)
    # Orgrimmar's winding canyon streets, Darnassus' temple gardens.
    for x, y, w, h in ((363,438,10,5), (345,435,7,6), (371,423,7,6), (354,423,7,5),
                       (83,103,4,6), (85,116,5,4), (103,108,5,5), (95,100,6,4)):
        p = ring(x,y,w,h,9)
        fill(image, p, plaza)
        stroke(image, p, masonry, 1.6, True)
        stroke(image, p, street, .5, True)
    road("346 434 352 437 363 438 360 431 364 428 371 424 373 428")
    road("352 437 354 428 352 422 346 423 345 433")
    road("360 431 356 427 363 420 370 422")
    road("83 103 89 108 83 115 88 119 95 114 94 107 103 107")
    road("83 103 94 100 101 99 104 109 96 114 85 115")


def road_curves():
    """Smooth routes in pieces so the two sides of a junction still meet."""
    roads = [(points(line), is_main) for group, is_main in
             ((chart.TRAILS, False), (chart.ROADS, True)) for line in group]
    junctions = {tuple(a[i]) for a, _ in roads for i in (0, -1)}
    for road, main in roads:
        corners = [i for i, p in enumerate(road) if tuple(p) in junctions]
        pieces = [curve(road[i:j+1])[:-1] for i,j in zip(corners, corners[1:])]
        yield np.vstack([*pieces, road[-1]]), main


def routes(image, inks):
    # Ferry links are deliberately broken and cooler than overland roads.
    sea_ink = inks["ship"]
    for path in chart.SAIL + chart.LOOP:
        poly = curve(path, 5)
        steps = np.r_[0, np.cumsum(np.linalg.norm(np.diff(poly, axis=0), axis=1))]
        for t in np.arange(0, steps[-1], 7):
            dash = np.column_stack([np.interp([t, t+3], steps, a) for a in poly.T])
            stroke(image, dash, sea_ink, .65)
        if path in chart.LOOP:
            for t in np.arange(steps[-1]*.5 % 112, steps[-1]-5, 112):
                point, end = np.column_stack([np.interp([t, t+4], steps, a) for a in poly.T])
                u = (end-point)*.9
                v = np.array([u[1], -u[0]])*.65
                stroke(image, [point+v-u, point, point-v-u], sea_ink, 1)
    routes = list(road_curves())
    # Paint intersections in passes to keep every route continuous. Only
    # the main corridors use yellow. No colors imply live traffic conditions.
    for main, passes in [
        (False, (("edge", 2.6), ("avenue", 1.6))),
        (True, (("crossing", 4.8), ("artery_edge", 3.1), ("artery", 2.2))),
    ]:
        for ink, width in passes:
            for path, primary in routes:
                if primary == main:
                    stroke(image, path, inks[ink], width)
    # Slips, quay arms and the Thandol Span.
    for deck in ("786 380 787 392", "145 247 150 247 156 249 163 247",
                 "152 243 152 251", "365 654 378 654", "920 618 935 620",
                 "372 781 386 779", "635 616 646 623", "719 443 710 443",
                 "336 539 342 541 346 546", "665 868 673 869",
                 "716 322 715 333", "153 157 151 166", "205 390 213 390 218 395",
                 "55 677 68 677", "84 679 89 679",
                 "181 383 185 388 191 389"):
        stroke(image, deck, inks["bridge"], 2.5)
        stroke(image, deck, inks["avenue"], 1)


def verify(layers):
    """Smoke checks for a future change in the projected atlas or paths."""
    inside, land = layers
    routes = np.vstack([line for line, _ in road_curves()] +
                       [points(line)[[0,-1]] for line in chart.SAIL + chart.LOOP])
    for name in CAPITALS + TOWNS:
        pos = np.asarray(loc(name))
        x, y = np.rint(S*pos).astype(int)
        if not inside[y, x]:
            raise ValueError(f"Review shoreline at {name}")
        if name != "Tidegear Coast" and np.linalg.norm(routes-pos, axis=1).min() > 6:
            raise ValueError(f"Review road or dock at {name}")
    # Skip the loading piers at either end. A round trip can be reversed,
    # but all three legs of the northern one-way loop must meet in sequence.
    for i, path in enumerate(chart.LOOP):
        if not np.array_equal(points(path)[0], points(chart.LOOP[i-1])[-1]):
            raise ValueError("The northern loop is broken")
    for path in chart.SAIL + chart.LOOP:
        line = curve(path, 5)
        steps = np.r_[0, np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))]
        times = np.arange(12, steps[-1]-12, .25)
        xs, ys = [np.rint(S*np.interp(times, steps, a)).astype(int) for a in line.T]
        if np.any(land[ys, xs] > .5):
            raise ValueError(f"Ship corridor crosses land: {path}")
    print(f"{len(TOWNS) + len(CAPITALS)} settlements, {len(chart.ROADS)} primary and "
          f"{len(chart.TRAILS)} secondary road sections, {len(chart.SAIL)+len(chart.LOOP)} sea links")


def pack(image):
    header = struct.pack("<BBB9xHHBB", 0, 0, 2, SIZE, SIZE, 32, 8)
    return header + cv2.cvtColor(image[::-1], cv2.COLOR_RGB2BGRA).tobytes()


def main():
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--check", action="store_true", help="compare with the shipped TGA files")
    args.add_argument("--preview", type=Path, help="write optional PNG proofs outside the game")
    opts = args.parse_args()
    layers = shoreline()
    verify(layers)
    if not opts.check:
        OUTPUT.mkdir(parents=True, exist_ok=True)
    for title in ("Day", "Night"):
        night = title == "Night"
        image = print_sheet(layers[0], night)
        blob = pack(image)
        path = OUTPUT / (title + ".tga")
        if not opts.check:
            path.write_bytes(blob)
        if path.read_bytes() != blob:
            raise ValueError(f"Art drift: {path}")
        if opts.preview:
            bgr = cv2.cvtColor(image, cv2.COLOR_RGB2BGR)
            detail = np.concatenate([bgr[1090:1510,1180:1840], bgr[60:480,50:710],
                                     bgr[480:900,250:910]], axis=0)
            if not cv2.imwrite(str(opts.preview / f"{title}-detail.png"), detail):
                raise OSError("Detail file not written")
            for size in (376, 1024):
                proof = cv2.resize(bgr, (size, size), interpolation=cv2.INTER_AREA)
                if not cv2.imwrite(str(opts.preview / f"{title}-{size}.png"), proof):
                    raise OSError("Proof file not written")
        print(title, len(blob), hashlib.sha256(blob).hexdigest())


if __name__ == "__main__":
    main()
