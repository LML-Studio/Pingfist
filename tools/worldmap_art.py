"""Draw the original iPeel cartography. Run from the repository root.

    python -B tools/worldmap_art.py
    python -B tools/worldmap_art.py --check

Offline build only. Requires NumPy and OpenCV. The basemap is generated
from paths and numeric locations. No client data, imagery or network inputs.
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


def noise(rng, size):
    """Bicubic interpolation of a random lattice at an indicated map spacing."""
    n = int(1024/size) + 2
    a = rng.standard_normal((n, n), dtype=np.float32)
    return cv2.resize(a, (SIZE, SIZE), interpolation=cv2.INTER_CUBIC)


def terrain():
    rng = np.random.default_rng(9538)
    blank = np.zeros((SIZE, SIZE), np.uint8)
    coast = blank.copy()
    for polys, value in [(chart.COASTS, 255), (chart.LAKES, 0), (chart.ISLES, 255)]:
        for poly in polys:
            fill(coast, poly, value)
    # Apply the same small coastal displacements to both themes.
    yy, xx = np.indices(coast.shape, dtype=np.float32)
    for xy in (xx, yy):
        xy += S*(1.25*noise(rng, 7) + .72*noise(rng, 3) + .33*noise(rng, 1.2))
    coast = cv2.remap(coast, xx, yy, cv2.INTER_NEAREST)
    # Sparse islets by rocky coasts. Keep beaches and the ferry docks clear.
    rng_rocks = random.Random(718)
    channels = blank.copy()
    for path in chart.SAIL + chart.LOOP:
        stroke(channels, curve(path, 5), 255, 8)
    for x, y, r in ((447,371,41), (397,406,15), (388,547,20), (366,622,37),
                    (384,674,21), (66,630,30), (65,692,38), (138,330,32),
                    (182,195,36), (597,292,45), (696,435,36), (676,785,36),
                    (923,612,39), (869,730,26), (787,391,25), (888,308,22)):
        for _ in range(10):
            px = round((x + r*rng_rocks.uniform(-1, 1))*S)
            py = round((y + r*rng_rocks.uniform(-1, 1))*S)
            if not coast[py, px]:
                rx, ry = rng_rocks.randint(1, 6), rng_rocks.randint(1, 4)
                angle = rng_rocks.randrange(180)
                if not channels[py, px]:
                    cv2.ellipse(coast, (px, py), (rx, ry), angle, 0, 360, 255, -1)
    for width, line in chart.RIVERS:
        stroke(coast, curve(line), 0, width)
    inside = (coast >= 128).astype(np.uint8)
    # Distance to sea and inland water forms a continental shelf.
    land = cv2.distanceTransform(inside, cv2.DIST_L2, 5) / S
    sea = cv2.distanceTransform(1 - inside, cv2.DIST_L2, 5) / S
    biome = blank.copy()
    for key, poly in chart.LAND:
        fill(biome, poly, BIOMES.index(key))
    xx += 5*noise(rng, 19)
    yy += 5*noise(rng, 19)
    biome = cv2.remap(biome, xx, yy, cv2.INTER_NEAREST)
    # Soft variations over individual ridgelines and sharp folded features.
    ridges = np.zeros_like(xx)
    for width, path in chart.RIDGES:
        a = curve(path)
        left, top = np.maximum(0, np.floor((a.min(0) - width*3)*S)).astype(int)
        right, bottom = np.minimum(SIZE, np.ceil((a.max(0) + width*3)*S)).astype(int)
        tile = np.ones((bottom-top, right-left), np.uint8)
        stroke(tile, a - [left/S, top/S], 0, .6)
        distance = cv2.distanceTransform(tile, cv2.DIST_L2, 5) / (width*S)
        dst = ridges[top:bottom, left:right]
        np.maximum(dst, np.exp(-distance**1.5), out=dst)
    ridge = cv2.remap(ridges, xx, yy, cv2.INTER_LINEAR)
    high = noise(rng, 39)
    grove = noise(rng, 8)
    low = noise(rng, 3)
    rough = .12*noise(rng, 14) + .1*grove + .075*low + .03*noise(rng, 1.4)
    elevation = (ridge*(.8+.15*high+rough) + .05*high + .18*rough)*np.minimum(1., land/4)
    dy, dx = np.gradient(cv2.GaussianBlur(elevation, (5, 5), 1.0))
    light = np.clip((dy+dx)*6, -1, 1)
    shade = 58*light + 13*elevation + 2*rough
    # Thin hypsometric contour bands and broken forest canopy.
    shade -= 12*(np.mod(elevation, .14) < .025)*(elevation > .14)
    shade += np.select([grove+.55*low > .6, grove+.45*low < -.5], [5, -7], 0)
    # Show the Maelstrom as a whirl of ocean depth bands.
    y, x = np.indices(coast.shape, dtype=np.float32)
    x, y = x/S - 508, y/S - 512
    dist, angle = np.hypot(x, y*1.12), np.arctan2(y*1.12, x)
    swirl = np.sin(5*angle + dist*.25 + .14*high)
    eddy = (swirl * 12 + np.maximum(0, swirl-.78)*70)*np.maximum(0, 1 - dist/89)
    sea_shade = 2*high + eddy - 24*np.maximum(0, 1 - dist/12)
    sea_shade += 2*((np.mod(x, 64) < .75) | (np.mod(y, 64) < .75))
    return biome, shade, sea, sea_shade, inside, land


BIOMES = "plain grove pine snow waste heath steppe clay shale marsh salt sand ash".split()
# Light and dark are independently printed to keep water, passes and roads
# recognizable at low brightness. Avoid pure black or white under text.
DAY = "c3dc9b 86c899 6aaf92 e4f0f6 b6b18a dfbc86 ead493 e79f73 bdb79d 98c39f fff1d2 f2d29a ab9089"
NIGHT = "335658 245f55 1e4b4c 445d75 47495d 604b42 605742 6e4c42 3e4857 33585a 746856 69573f 584353"
SHELF = [0, .55, 1.45, 4, 7, 8, 16, 17, 30, 31, 49, 50, 92, 140]
DAY_SEA = "357f97 498da6 d3faf1 97e1e6 94dce5 7ecddb 77cadd 68bed8 6abeda 5fb3d5 5cb3d5 52acd0 46a1cd 429cc7"
NIGHT_SEA = "5595a2 497a88 286173 1a435c 18415a 163951 163750 123049 112f49 0e2943 0e2841 0c253e 0a2038 091c33"


def paint(layers, night):
    biome, shade, sea, sea_shade, inside, _ = layers
    palette = np.asarray([color(k) for k in (NIGHT if night else DAY).split()], np.float32)
    shelf = np.asarray([color(k) for k in (NIGHT_SEA if night else DAY_SEA).split()], np.float32)
    image = np.empty((SIZE, SIZE, 3), np.uint8)
    for i in range(3):
        ramp = palette[biome, i]
        ramp = .42*ramp + .58*cv2.GaussianBlur(ramp, (33,33), 6)
        land = ramp + shade * (.6 if night else 1)
        water = np.interp(sea, SHELF, shelf[:, i]) + sea_shade * (.7 if night else 1)
        image[:, :, i] = np.where(inside, land, water).clip(0, 255).astype(np.uint8)
    return image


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


def blocks(image, night, layers):
    land = layers[-1]
    rng = random.Random(375)
    # Vernacular buildings away from cities. A pale roof catches daylight,
    # the same lot carries one dim window when the night layer is active.
    built = color("504559" if night else "d5baa4")
    roof = color("f3b774" if night else "a88170")
    mortar = color("c6abb6" if night else "ffedcf")
    # Minor settlements without a Taxi anchor, drawn in the same local idiom.
    villages = ((149,111), (155,80), (168,104), (357,482), (353,517),
                (207,595), (374,781), (142,614), (671,669), (709,515),
                (682,213), (685,647), (618,208), (686,219), (631,735))
    for x, y in [loc(name) for name in TOWNS] + list(villages):
        for _ in range(16):
            v = (rng.gauss(x, 4), rng.gauss(y, 3.5))
            if land[round(v[1]*S), round(v[0]*S)] < 2:
                continue
            a, b = rng.uniform(.85, 1.55), rng.uniform(.7, 1.35)
            rect = cv2.boxPoints((v, (2.4*a, 2.4*b), rng.choice([30, 30, -45, -45, 45, 0])))
            fill(image, rect, built)
            fill(image, v + .65*(rect-v), roof)
            stroke(image, v + .65*(rect[:2]-v), mortar, .5)


def texture(image, night, layers):
    biome, _, _, _, _, land = layers
    # Distinguish forest from open country with tiny two-tone canopies.
    tree, sand = (1, 2, 9), (6, 7, 11)
    rng = random.Random(376)
    for _ in range(76000):
        y, x = rng.randrange(SIZE), rng.randrange(SIZE)
        if land[y, x] < 2:
            continue
        ink = image[y, x].astype(int)
        p, q = x/S, y/S
        if biome[y, x] in tree:
            r = rng.uniform(.55, 1.75)
            dark = tuple(map(int, np.clip(ink-[21, 17, 12], 0, 255)))
            light = tuple(map(int, np.clip(ink+[12, 19, 8], 0, 255)))
            if biome[y, x] == 2:
                fill(image, [(p-r, q+r), (p, q-1.5*r), (p+r, q+r)], dark)
                fill(image, [(p-r, q+r), (p, q-1.5*r), (p, q+r)], light)
            else:
                disk(image, (p+.25, q+.3), r, dark)
                disk(image, (p-.35, q-.4), r*.9, light)
        elif biome[y, x] in sand and rng.random() < .18 and land[y, x] > 4:
            pale = tuple(map(int, np.clip(ink+[14, 10, 5], 0, 255)))
            stroke(image, [(p-1, q+1), (p, q), (p+3, q)], pale, .45)

    # Small fields at Westfall, Elwynn, Tirisfal and Hillsbrad.
    for x, y in ((638,709), (657,724), (642,692), (654,687), (678,684),
                 (713,681), (742,673), (654,201), (704,215), (699,301),
                 (745,320), (719,310), (773,206), (805,331), (805,357)):
        angle = rng.choice([-30,-15,10,20,45])*math.pi/180
        u = np.array([math.cos(angle), math.sin(angle)])
        v = np.array([-u[1], u[0]])
        for i in range(-2, 3):
            for j in range(-1, 2):
                center = np.array([x,y]) + u*5*i + v*8*j
                a, b = np.rint(center*S).astype(int)
                if land[b, a] < 4 or rng.random() < .25:
                    continue
                ink = image[b, a].astype(int)
                field = tuple(map(int, np.clip(ink+rng.choice([-9,4,11]), 0, 255)))
                edge = tuple(map(int, np.clip(ink-13, 0, 255)))
                corners = np.stack((center-u*2-v*3.5,center+u*2-v*3.5,
                                    center+u*2+v*3.5,center-u*2+v*3.5))
                fill(image, corners, field)
                for p in (-1, 1):
                    stroke(image, [center+u*p-v*3.4, center+u*p+v*3.4], edge, .5)

    # Faceted high passes. Use the local hypsometric ink to avoid a new
    # colour family under the live labels.
    for breadth, path in chart.RIDGES:
        for x, y in points(path):
            radius = rng.uniform(.4, .8)*breadth
            if land[round(y*S),round(x*S)] < radius:
                continue
            base = image[round(y*S),round(x*S)].astype(int)
            left = tuple(map(int, np.clip(base+[20,22,19], 0, 255)))
            right = tuple(map(int, np.clip(base-[26,27,24], 0, 255)))
            top = np.array([x, y]) + radius*np.array([-.2,-.9])
            ridge = np.array([x, y]) + radius*np.array([.23,.15])
            foot = np.array([x, y]) + radius*np.array([0,.65])
            fill(image, [top, [x-radius,y+.4*radius], foot, ridge], left)
            fill(image, [top, [x+radius,y+.6*radius], foot, ridge], right)


def ports(image, night):
    """Draw diagrammatic civic layouts, fitted to the six city map extents."""
    plaza = color("634d50" if night else "efcfb0")
    masonry = color("23283b" if night else "a78978")
    street = color("e6a86f" if night else "fff7dc")
    water = color("173950" if night else "56b4da")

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


def routes(image, night):
    # Ferry links are deliberately broken and cooler than overland roads.
    sea_ink = color("78a9be" if night else "d2fcff")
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
    bed = color("252737" if night else "946644")
    road = color("ed9654" if night else "ffbe64")
    local = color("dcb297" if night else "fffbe3")
    for path, main in routes:
        stroke(image, path, bed, 2.65 if main else 1.5)
    for path, main in routes:
        stroke(image, path, road if main else local, 1.75 if main else .8)
    for path, main in routes:
        if main:
            stroke(image, path, color("ffdd9c" if night else "fff6de"), 1)
    # Slips, quay arms and the Thandol Span.
    for deck in ("786 380 787 392", "145 247 150 247 156 249 163 247",
                 "152 243 152 251", "365 654 378 654", "920 618 935 620",
                 "372 781 386 779", "635 616 646 623", "719 443 710 443",
                 "336 539 342 541 346 546", "665 868 673 869",
                 "716 322 715 333", "153 157 151 166", "205 390 213 390 218 395",
                 "55 677 68 677", "84 679 89 679",
                 "181 383 185 388 191 389"):
        stroke(image, deck, bed, 2.5)
        stroke(image, deck, local, 1)


def verify(layers):
    """Smoke checks for a future change in the projected atlas or paths."""
    _, _, _, _, inside, land = layers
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
    layers = terrain()
    verify(layers)
    if not opts.check:
        OUTPUT.mkdir(parents=True, exist_ok=True)
    for title in ("Day", "Night"):
        night = title == "Night"
        image = paint(layers, night)
        texture(image, night, layers)
        blocks(image, night, layers)
        ports(image, night)
        routes(image, night)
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
