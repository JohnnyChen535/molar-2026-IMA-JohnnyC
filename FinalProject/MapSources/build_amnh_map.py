# Adds the American Museum of Natural History's floors and route halls to MuseumMaps.json.
# Run from the FinalProject folder:
#   python3 MapSources/build_amnh_map.py MuseumPassport/Maps/MuseumMaps.json
import json, sys

out = sys.argv[1]
maps = json.load(open(out))

# The floor pictures come from render_amnh_map.swift. Each one is 2160 x 2160.
SIZE = 2160
SOURCE = 'https://www.amnh.org/content/download/385996/5752508/file/english-map.pdf'

floors = []
for number in ['LL', '1', '2', '3', '4']:
    floors.append({'id': 'amnh-' + number, 'museumID': 'amnh', 'name': 'Floor ' + number,
                   'image': 'amnh-floor-' + number, 'width': SIZE, 'height': SIZE,
                   'source': SOURCE,
                   'credit': '© American Museum of Natural History. Official visitor map.',
                   'version': 'Printable map dated September 15, 2026 · read December 11, 2026'})

# A hall with four straight walls: left, top, right, bottom.
def box(left, top, right, bottom):
    return [[left, top], [right, top], [right, bottom], [left, bottom], [left, top]]

# The route halls. I traced each outline over the floor picture.
# Points are fractions of the picture, like the MoMA galleries.
halls = [
    ('amnh-ocean-life', '1', 'Ocean Life', box(0.245, 0.585, 0.415, 0.755)),
    ('amnh-meteorites', '1', 'Meteorites',
     [[0.10, 0.13], [0.128, 0.105], [0.185, 0.105], [0.20, 0.12], [0.225, 0.12],
      [0.225, 0.178], [0.20, 0.203], [0.117, 0.203], [0.10, 0.185], [0.10, 0.13]]),
    ('amnh-gems-minerals', '1', 'Gems and Minerals', box(0.225, 0.118, 0.437, 0.203)),
    ('amnh-african-mammals', '2', 'African Mammals',
     [[0.52, 0.585], [0.56, 0.585], [0.56, 0.60], [0.593, 0.63], [0.593, 0.715],
      [0.56, 0.745], [0.56, 0.757], [0.52, 0.757], [0.52, 0.745], [0.487, 0.715],
      [0.487, 0.63], [0.52, 0.60], [0.52, 0.585]]),
    ('amnh-rotunda', '2', 'Rotunda', box(0.445, 0.808, 0.64, 0.885)),
    ('amnh-pacific-peoples', '3', 'Pacific Peoples', box(0.202, 0.118, 0.438, 0.201)),
    ('amnh-saurischian', '4', 'Saurischian Dinosaurs', box(0.487, 0.587, 0.58, 0.757)),
    ('amnh-ornithischian', '4', 'Ornithischian Dinosaurs', box(0.245, 0.80, 0.413, 0.885)),
]

rooms = []
for room_id, floor, name, ring in halls:
    # The halls have names, not numbers.
    rooms.append({'id': room_id, 'museumID': 'amnh', 'floorID': 'amnh-' + floor,
                  'number': '', 'name': name,
                  'latitude': 0, 'longitude': 0, 'size': 0, 'rings': [ring]})

maps['floors'] = [f for f in maps['floors'] if f['museumID'] != 'amnh'] + floors
maps['rooms'] = [r for r in maps['rooms'] if r['museumID'] != 'amnh'] + rooms
json.dump(maps, open(out, 'w'), ensure_ascii=False, separators=(',', ':'))
print(len(floors), 'floors and', len(rooms), 'halls')
