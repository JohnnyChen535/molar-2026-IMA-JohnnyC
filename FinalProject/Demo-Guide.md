# Museum Passport Demo

Allow about 3 minutes. Use the current saved progress; there is no need to clear earlier check-ins.

## Before class

1. Open `MuseumPassport.xcodeproj` and run the MuseumPassport scheme.
2. For an iPhone, select your development team in Signing & Capabilities and choose the connected phone as the run destination.
3. Confirm the app opens and The Met floor map appears.
4. Sign in on the Account page and check that the phone is online, so the ranking can load.
5. Upload the FinalProject folder before adding the project link and Week 12 record to the course Wiki.

## Walkthrough

1. Open Explore. If you are in 370 Jay Street, the arrival card should already be showing. Tap "Check in".

   “The app reads my location while it is open. When I am within 150 meters of a place, it tells me I have arrived. I added this building so I can show it here.”

   Then show the notebook map: drag it, and tap the list button to slide in the places sidebar with the distance to each museum.

   “Museum Passport helps me keep a personal record of museum visits. This version has four museums in New York, with gallery routes at The Met, MoMA, and the Natural History museum.”

2. Select The Met.

   “The museum page opens on the real city map. The room shapes come from the official Met map, and I put them back at their real latitude and longitude, so the floor plan sits on the Met's building on Fifth Avenue.”

3. Pinch the map so the gallery numbers appear, then switch between Floors 1, 2, and 3 with the picker.

   “Big rooms show their numbers first. As I zoom in, smaller rooms get numbers too, so they never overlap. The black icons are restrooms, cafes, shops, and coat checks.”

4. Tap any gallery on the map and check in. Then open a gray route gallery from the list. Each one shows an artwork and a question to think about. If it is already checked in, show its saved state.

   “Every one of the 440 numbered galleries can be checked in. The twelve gray ones are my route, with introductions and artworks, and they earn the Met stamp. A check-in saves the gallery ID and the time, and the map fills that room in black.”

5. Switch to Floor 2 with the picker, then tap a gallery in the list.

   “The list follows the floor picker, so it shows the route galleries on the floor I am looking at. Tapping one moves the map to it. A classmate who tested the app could not find the Floor 2 galleries, so I changed the list to work this way.”

6. Open Passport.

   Turn the pages by swiping left, or with the arrows at the bottom: stamps, achievements, records, the card albums, and the check-in diary.

   “Passport is a notebook. It shows the stamps, my achievements, my records, and the cards I unlocked, and each page is drawn in its own way. Every number is counted from my check-ins. With an account, my numbers are saved online and the ranking compares me with the other people who signed up.”

   Open one collected artwork card, then one ranking. Show the Account page from the person button.

   “The account uses Firebase. I did not add a package; the app sends the requests itself with URLSession and reads the JSON with Codable.”

7. Open MoMA. Tap a gallery on the floor picture, then open Gallery 501 from the route list.

   “MoMA uses the museum's own floor pictures. I read each gallery's shape from the official SVG file, so the galleries can be tapped. The Starry Night is in Gallery 501, according to MoMA's open collection data.”

8. If time allows, relaunch the app to show saved progress, or open Natural History and tap the Ocean Life hall on Floor 1.

   “Progress is stored on this phone. The Natural History museum uses its printable map, and I traced eight famous halls over it. The Guggenheim has its map and one check-in for now. NFC and a Guggenheim route are future work.”

## Explaining the code

- `CityMapView.swift` is the notebook map. The map is made gray and then tinted with two blend modes: screen turns dark lines into the ink color, and multiply turns white into the paper color. The pins are drawn above the map; `placePins` asks the map where each coordinate is on the screen every time the map moves. The names of the three museums around Central Park go on different sides of their pins so they do not cover each other.
- `LocationModel.swift` gets location updates. For each update, a for loop measures the distance to every place and remembers one that is closer than 150 meters.
- `MuseumData.swift` contains the museums and their route galleries. The Met's artworks come from the Met Collection API, and the Natural History exhibits come from the museum's exhibit pages. Each gallery has a `museumID`, so a for loop can find the galleries of one museum.
- `FloorMapData.swift` reads the floors, galleries, and gray background shapes from the bundled JSON file. `MapSources/build_met_map.py` made that file from the official map geometry.
- `MetMapView.swift` wraps an `MKMapView`. Each gallery is an `MKPolygon` whose points are latitudes and longitudes. `showFloor` removes the old floor's shapes and adds the new ones, without moving the camera. `rendererFor` picks each shape's color: white, gray for the route, black after check-in. When you tap, the map turns the screen point into a coordinate, and `contains` checks each gallery: it counts how many edges a line from the point crosses, and an odd number means inside.
- `FloorMapCanvas.swift` shows the MoMA, Guggenheim, and Natural History pictures with pinch to zoom. The gallery points are fractions of the picture: an x value of 0.5 means halfway across. Multiplying by the picture's width and height gives the drawing position, and the same shapes are used to find the tapped gallery.
- `MuseumView.swift` puts the floor picker, map, and gallery list on one screen, and shows the gallery sheet. `floorAreas` is a for loop that keeps the route galleries whose room is on the picked floor.
- `Achievements.swift` works out every achievement from the check-ins with for loops. `minutes(at:)` groups a museum's check-ins by day and adds up the time from the first to the last one.
- `AccountStore.swift` talks to Firebase. `signUp` and `signIn` post the email and password as JSON and get back a user id and a token. `sync` saves my name and three numbers in my own record, then loads every record and turns them into `Visitor` values. Firestore wraps each value in an object that names its type, like `{"integerValue": "12"}`, so small `Codable` structs match that shape.
- `PassportView.swift` is the Passport notebook. A `TabView` with the page style holds the pages, and `page` is a `@State` number that says which one is open. Swiping changes it, and the two arrows add or subtract one. `pageCount` is three fixed pages, plus one album for each museum with a route, plus the diary pages. `diaryPage` shows twelve check-ins: page 0 shows rows 0 to 11, page 1 shows rows 12 to 23.
- `NotebookParts.swift` has the small drawn pieces. `PenLine` and `ReceiptShape` are `Shape`s: each one builds a `Path` by moving to a point and adding lines. The zigzag edge of the receipt is a for loop that goes down and up across the bottom.
- `PassportStore.swift` keeps one array of check-ins. Stamps and counts are worked out from that array. It encodes the array as JSON data in UserDefaults and loads it when the app opens again.

The main supplementary topic to explain is turning the official map's tile coordinates back into latitude and longitude (in `MapSources/build_met_map.py`), and drawing them with MapKit.

## iPhone checks

- [ ] Walk up to a place and confirm the arrival card appears; close it and confirm it stays closed.
- [ ] Drag and pinch the city map and confirm the pins stay on their places.
- [ ] Open and close the places sidebar.
- [ ] Pinch and drag the map without accidentally selecting a room.
- [ ] Tap galleries at different zoom levels and confirm the correct one opens.
- [ ] Tap outside the galleries and confirm nothing opens.
- [ ] Move and zoom the Met map, then switch floors back and forth quickly; confirm the map stays where it was.
- [ ] Switch floors and confirm each floor lines up with the building on the map.
- [ ] Switch floors and confirm the list shows only that floor's route galleries.
- [ ] Zoom in and confirm more gallery numbers appear without overlapping.
- [ ] Confirm the facility icons sit in the right places.
- [ ] Tap a small gallery after zooming and confirm the right one opens.
- [ ] Check in a new gallery and check that the fill follows its room outline.
- [ ] Undo a check-in and confirm the map and Passport update.
- [ ] Check in twice at one museum a few minutes apart and confirm the time record grows.
- [ ] Earn an achievement and confirm it shows a check mark.
- [ ] Turn every Passport page by swiping and with the arrows.
- [ ] Open a ranking while signed in and confirm your row is highlighted.
- [ ] Tap MoMA galleries on Floors 2, 4, and 5 and confirm the right one opens.
- [ ] Create an account and confirm your name appears in all three rankings.
- [ ] Sign out, sign in again, and confirm the ranking loads.
- [ ] Try a wrong password and confirm the message is clear.
- [ ] Check in a new gallery, open a ranking, and confirm your number went up.
- [ ] Turn on Airplane Mode and confirm check-ins still work and the ranking shows a message.
- [ ] Check in at the Guggenheim and confirm its stamp appears.
- [ ] Open Natural History, tap a hall on each floor, and confirm the right card opens.
- [ ] Check in and confirm the phone gives a short tap.
- [ ] Close and reopen the app; confirm check-ins remain saved.
- [ ] Try larger text and VoiceOver, using the gallery list.
