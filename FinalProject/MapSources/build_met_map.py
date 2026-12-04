# Rebuilds the Met floors, galleries, and background shapes in MuseumMaps.json
# from Met-Geometry.json, as latitude and longitude for MapKit.
# Run from the FinalProject folder:
#   python3 MapSources/build_met_map.py . MuseumPassport/Maps/MuseumMaps.json
import json, math, sys

root, out = sys.argv[1], sys.argv[2]
geo = json.load(open(root + '/MapSources/Met-Geometry.json'))
old = json.load(open(root + '/MuseumPassport/Maps/MuseumMaps.json'))
# Official gallery names by gallery number, saved from the Met's public map.
names = json.load(open(root + '/MapSources/Met-Gallery-Names.json'))

# Met-Geometry.json uses zoom-17 vector tile units, moved so tile (38606, 49248)
# is the origin and turned 61 degrees to match the official map.
# These steps undo that, then turn tile units into latitude and longitude.
ANGLE = math.radians(61)
BASE_X = 38606 * 4096
BASE_Y = 49248 * 4096
WORLD = 4096 * 2 ** 17
# Meters per tile unit at the Met's latitude.
METERS = 40075016.686 * math.cos(math.radians(40.78)) / WORLD

def to_lat_lng(point):
    u, v = point
    x = u * math.cos(ANGLE) + v * math.sin(ANGLE) + BASE_X
    y = -u * math.sin(ANGLE) + v * math.cos(ANGLE) + BASE_Y
    lng = x / WORLD * 360 - 180
    lat = math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * y / WORLD))))
    return [round(lat, 7), round(lng, 7)]

def polygons(feature):
    g = feature['geometry']
    return [g['coordinates']] if g['type'] == 'Polygon' else g['coordinates']

def center(ring):
    # Area centroid of the outer ring, used for the label.
    a = cx = cy = 0
    for (x1, y1), (x2, y2) in zip(ring, ring[1:] + ring[:1]):
        c = x1 * y2 - x2 * y1
        a += c; cx += (x1 + x2) * c; cy += (y1 + y2) * c
    if abs(a) < 1e-9:
        return sum(p[0] for p in ring) / len(ring), sum(p[1] for p in ring) / len(ring)
    return cx / (3 * a), cy / (3 * a)

order = ['G', '1', '1M', '2', '3', '4', '5']
floors, rooms, shapes = [], [], []
for level in order:
    fid = 'met-' + level
    floors.append({'id': fid, 'museumID': 'met', 'name': 'Floor ' + level, 'image': '',
                   'width': 0, 'height': 0,
                   'source': 'https://maps.metmuseum.org/',
                   'credit': 'Map geometry © Living Map / The Met.',
                   'version': 'Map snapshot · November 13, 2026'})
    for f in geo:
        if f['floor'] != level:
            continue
        for poly in polygons(f):
            # First ring is the outline, the others are holes.
            rings = [[to_lat_lng(p) for p in ring] for ring in poly]
            lat, lng = to_lat_lng(center(poly[0]))
            if f['type'] == 'gallery' and f['name']:
                # Shorter side of the room in meters. The app uses it to decide
                # when the room is big enough on screen to show its number.
                xs = [p[0] for p in poly[0]]
                ys = [p[1] for p in poly[0]]
                size = min(max(xs) - min(xs), max(ys) - min(ys)) * METERS
                rid = 'met-' + f['name']
                rooms.append({'id': rid, 'museumID': 'met', 'floorID': fid, 'number': f['name'],
                              'name': names.get(f['name'], 'Gallery ' + f['name']),
                              'latitude': lat, 'longitude': lng, 'size': round(size, 1), 'rings': rings})
            else:
                kind = {'floor': 'floor', 'corridor': 'corridor', 'back_of_house': 'staff'}.get(f['type'], 'facility')
                default_names = {'toilet': 'Restroom', 'cloakroom': 'Coat check', 'tickets': 'Tickets'}
                name = f['name'] or default_names.get(f['type'], '')
                # type keeps the source category (toilet, cafe, shop...) so the app can pick an icon.
                shapes.append({'floorID': fid, 'kind': kind, 'type': f['type'], 'name': name,
                               'latitude': lat, 'longitude': lng, 'rings': rings})

# Keep the floors and rooms of the other museums as they are.
other_floors = [f for f in old['floors'] if f['museumID'] != 'met']
other_rooms = [r for r in old['rooms'] if r['museumID'] != 'met']
json.dump({'floors': floors + other_floors, 'rooms': rooms + other_rooms, 'shapes': shapes},
          open(out, 'w'), ensure_ascii=False, separators=(',', ':'))
print(len(rooms), 'rooms', len(shapes), 'shapes')
