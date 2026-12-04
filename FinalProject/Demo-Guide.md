# Museum Passport Demo

Allow about 3 minutes. Use the current saved progress; there is no need to clear earlier check-ins.

## Before class

1. Open `MuseumPassport.xcodeproj` and run the MuseumPassport scheme.
2. For an iPhone, select your development team in Signing & Capabilities and choose the connected phone as the run destination.
3. Confirm the app opens and The Met floor map appears.
4. Upload the FinalProject folder before adding the project link and Week 12 record to the course Wiki.

## Walkthrough

1. Open Explore and show the three museums on the map and in the list.

   “Museum Passport helps me keep a personal record of museum visits. My first version has three museums in New York, with one interactive route at The Met.”

2. Select The Met.

   “The museum page opens on the real city map. The room shapes come from the official Met map, and I put them back at their real latitude and longitude, so the floor plan sits on the Met's building on Fifth Avenue.”

3. Pinch the map so the gallery numbers appear, then switch between Floors 1, 2, and 3 with the picker.

   “Big rooms show their numbers first. As I zoom in, smaller rooms get numbers too, so they never overlap. The black icons are restrooms, cafes, shops, and coat checks.”

4. Tap any gallery on the map and check in. Then open a gray route gallery from the list. Each one shows an artwork and a question to think about. If it is already checked in, show its saved state.

   “Every one of the 440 numbered galleries can be checked in. The twelve gray ones are my route, with introductions and artworks, and they earn the Met stamp. A check-in saves the gallery ID and the time, and the map fills that room in black.”

5. Tap a Floor 2 gallery in the list while Floor 1 is showing.

   “The list and the map are connected, so the map switches to the right floor.”

6. Open Passport.

   “Passport shows the stamps, the artwork cards I unlocked, and every check-in with its time. Twelve Met galleries earn the Met stamp.”

7. If time allows, relaunch the app to show saved progress, or open MoMA or the Guggenheim.

   “Progress is stored on this phone. The other two museums have maps and one check-in for now. NFC and gallery routes for them are future work.”

## Explaining the code

- `MuseumData.swift` contains the museums and the twelve Met route galleries, each with an artwork from the Met Collection API. Each gallery has a `museumID`, so a for loop can find the galleries of one museum.
- `FloorMapData.swift` reads the floors, galleries, and gray background shapes from the bundled JSON file. `MapSources/build_met_map.py` made that file from the official map geometry.
- `MetMapView.swift` draws each gallery with `MapPolygon`. Each point is a latitude and longitude. When you tap, `MapReader` turns the screen point into a coordinate, and `contains` checks each gallery: it counts how many edges a line from the point crosses, and an odd number means inside.
- `FloorMapCanvas.swift` shows the MoMA and Guggenheim pictures with pinch to zoom.
- `MuseumView.swift` puts the floor picker, map, and gallery list on one screen, and shows the gallery sheet.
- `PassportStore.swift` keeps one array of check-ins. Stamps and counts are worked out from that array. It encodes the array as JSON data in UserDefaults and loads it when the app opens again.

The main supplementary topic to explain is turning the official map's tile coordinates back into latitude and longitude (in `MapSources/build_met_map.py`), and drawing them with MapKit.

## iPhone checks

- [ ] Pinch and drag the map without accidentally selecting a room.
- [ ] Tap galleries at different zoom levels and confirm the correct one opens.
- [ ] Tap outside the galleries and confirm nothing opens.
- [ ] Switch floors and confirm each floor lines up with the building on the map.
- [ ] Zoom in and confirm more gallery numbers appear without overlapping.
- [ ] Confirm the facility icons sit in the right places.
- [ ] Tap a small gallery after zooming and confirm the right one opens.
- [ ] Check in a new gallery and check that the fill follows its room outline.
- [ ] Undo a check-in and confirm the map and Passport update.
- [ ] Check in at MoMA and the Guggenheim and confirm their stamps appear.
- [ ] Close and reopen the app; confirm check-ins remain saved.
- [ ] Try larger text and VoiceOver, using the gallery list.
