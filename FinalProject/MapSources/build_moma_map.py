# Adds MoMA's galleries to MuseumMaps.json from the official floor SVGs.
# Run from the FinalProject folder:
#   python3 MapSources/build_moma_map.py . MuseumPassport/Maps/MuseumMaps.json
import json, re, sys

root, out = sys.argv[1], sys.argv[2]
maps = json.load(open(out))

# The SVG drawings are 783 x 286. Points are saved as fractions of that size,
# so they also fit the bigger PNG pictures in the app.
WIDTH = 783
HEIGHT = 286

# Gallery areas that have a name instead of a number in the SVG.
named = {
    '1_1North': '1 North', '1_1South': '1 South', '1_SculptureGarden': 'Sculpture Garden',
    '2_Atrium': 'Atrium', '2_2South': '2 South',
    '3_3North': '3 North', '3_3South': '3 South', '3_3East': '3 East',
    '4_Studio': 'Studio', '6_Galleries': 'Floor 6 Galleries',
}

def rect_points(attributes):
    x = float(re.search(r' x="([^"]+)"', attributes).group(1))
    y = float(re.search(r' y="([^"]+)"', attributes).group(1))
    w = float(re.search(r' width="([^"]+)"', attributes).group(1))
    h = float(re.search(r' height="([^"]+)"', attributes).group(1))
    return [[x, y], [x + w, y], [x + w, y + h], [x, y + h]]

def path_points(attributes):
    # These paths only use M (move), L (line), H (horizontal), V (vertical), and Z (close).
    d = re.search(r' d="([^"]+)"', attributes).group(1)
    points = []
    x = y = 0.0
    for command, numbers in re.findall(r'([MLHVZ])([^MLHVZ]*)', d):
        values = [float(v) for v in re.findall(r'-?\d+\.?\d*', numbers)]
        if command == 'M' or command == 'L':
            for i in range(0, len(values), 2):
                x, y = values[i], values[i + 1]
                points.append([x, y])
        elif command == 'H':
            for v in values:
                x = v
                points.append([x, y])
        elif command == 'V':
            for v in values:
                y = v
                points.append([x, y])
        elif command == 'Z':
            break
    return points

rooms = []
for level in '123456':
    svg = open(root + '/MapSources/MoMA-Floor-' + level + '.svg').read()
    for tag, svg_id, attributes in re.findall(r'<(rect|path) id="([^"]+)"([^>]*)>', svg):
        number = ''
        match = re.fullmatch(level + r'_(\d{3})', svg_id)
        if match:
            number = match.group(1)
            name = 'Gallery ' + number
            room_id = 'moma-' + number
        elif svg_id in named:
            name = named[svg_id]
            room_id = 'moma-' + name.lower().replace(' ', '-')
        else:
            continue
        points = rect_points(attributes) if tag == 'rect' else path_points(attributes)
        ring = [[round(x / WIDTH, 5), round(y / HEIGHT, 5)] for x, y in points]
        rooms.append({'id': room_id, 'museumID': 'moma', 'floorID': 'moma-' + level,
                      'number': number, 'name': name,
                      'latitude': 0, 'longitude': 0, 'size': 0, 'rings': [ring]})

maps['rooms'] = [r for r in maps['rooms'] if r['museumID'] != 'moma'] + rooms
json.dump(maps, open(out, 'w'), ensure_ascii=False, separators=(',', ':'))
print(len(rooms), 'MoMA rooms')
