# Museum Passport

Museum Passport is a SwiftUI iPhone project for exploring museums and keeping a personal record of visits. The city collection contains The Met, MoMA, the Guggenheim, and the American Museum of Natural History in New York.

Open [MuseumPassport.xcodeproj](MuseumPassport.xcodeproj) in Xcode and run the MuseumPassport scheme. The minimum target is iOS 17. There are no third-party app packages. Choose your development team under Signing & Capabilities when running on an iPhone.

## Current experience

1. Open Explore. The city map fills the screen and looks like a notebook page. Tap The Met's pin, or tap the list button to slide in the places sidebar and choose it there.
2. The museum page opens on the real city map with the Met's floor plan drawn on top, at its true location on Fifth Avenue.
3. Switch floors with the picker at the top. Pinch and drag to move around the map. Big galleries show their numbers first, and smaller ones appear as you zoom in. Black icons mark restrooms, places to eat, shops, coat checks, and tickets.
4. Tap any gallery on the map. The twelve route galleries are gray. The list below the map shows the route galleries on the floor you picked, and tapping one moves the map to it.
5. Tap "Check in here". The gallery turns black on the map. Route galleries also get a check mark in the list.
6. Open Passport. It is a notebook: swipe left and right, or tap the arrows at the bottom, to turn its pages and see stamps, achievements, records, artwork cards, and every check-in with its date and time.

All check-ins are manual and saved locally. A check-in can be undone from the gallery sheet. Location is optional. With it, the sidebar shows the distance to each place, and an arrival card appears when you are within 150 meters of one. NFC is deferred. There is no automatic attendance verification or automatic temporary-exhibition feed. An account is optional and is only needed for the online ranking.

The museum pages use system lists, navigation titles, and a segmented picker. There is one tab for exploring and one for the passport.

The idea of selecting a gallery on the map and seeing it highlighted came from [Curate](https://github.com/brentnettles/Curate). The behavior is written in Swift using this project's own map geometry and progress data; Curate's source code and SVG assets are not bundled in this app.

## Arrival prompt

While the app is open, it keeps reading your location. When you come within 150 meters of a place, a card on the map says "You have arrived at" with the place's name. For The Met, MoMA, and the Natural History museum the card opens the gallery map. For the Guggenheim and 370 Jay Street it checks you in. Closing the card keeps it closed for that place.

370 Jay Street in Brooklyn is on the map to show the arrival prompt in class. It has no indoor map and does not count as a museum stamp.

The 150 meters allow for GPS error near tall buildings. The prompt only shows that you are near the building; it cannot tell which gallery you are in.

## Notebook look

The city map page is styled as a notebook: cream paper, raw umber ink, a faint grid, and the Noteworthy handwriting font. The map is turned gray, darkened, and given more contrast, then tinted with a screen blend (ink) and a multiply blend (paper). Pins and text boxes are drawn on top of the tinted map so their text stays black. Three museums sit close together around Central Park, so their names go on different sides of the pins and do not cover each other. The museum pages and the account page keep the system look.

Passport uses the same paper, ink, and font, and it is laid out as a notebook whose pages turn left and right. The page number and two arrows sit at the bottom. Each page has its own look:

- Stamps: a round ink stamp for each museum. It is a dashed outline until the stamp is earned, then it is filled in. Tapping a stamp opens the museum.
- Achievements: a checklist with pen ticks, and a highlighter mark on the ones that are earned.
- Records: a receipt with a torn edge and dotted lines leading to each number. The ranking links are on a note taped under it.
- Cards: one album page for each museum with a route. Collected cards are taped in, and the missing ones are empty dashed frames that name the gallery.
- Check-ins: a diary on ruled lines with the day written in the margin, twelve check-ins to a page. More pages are added as the diary grows.

The card page and the ranking pages that open from Passport use the same notebook look.

## Stamps and artwork cards

- The Met: all 440 numbered galleries on the map can be checked in. Checking in the twelve route galleries earns the Met stamp: 111, 131, 154, 371, and 700 on Floor 1, and 614, 616, 638, 760, 771, 819, and 822 on Floor 2. The museum page also counts all checked-in galleries.
- MoMA: all 72 galleries and gallery areas on its floor maps can be checked in. Checking in the twelve route galleries earns the MoMA stamp: 501, 502, 503, 506, 513, 515, 517, and 521 on Floor 5, and 402, 408, 412, and 420 on Floor 4. Each has an artwork card, such as The Starry Night (501) and Campbell's Soup Cans (412).
- The Guggenheim does not have gallery check-ins yet, so one check-in on the museum page earns its stamp.
- American Museum of Natural History: eight halls on Floors 1–4 can be checked in, from the map or the list. Checking in all eight earns the stamp: Ocean Life, Meteorites, and Gems and Minerals on Floor 1, African Mammals and the Rotunda on Floor 2, Pacific Peoples on Floor 3, and the two dinosaur halls on Floor 4. The halls have names, not numbers. Each has an exhibit card, such as the Blue Whale, the Ahnighito meteorite, and Tyrannosaurus rex.
- Every route gallery has an artwork card, such as the Sphinx of Hatshepsut (131), William the hippopotamus (111), and Wheat Field with Cypresses (822). The card appears in Passport after checking in to that gallery.

Earning the Met stamp means the twelve-gallery route is complete; it does not mean the entire museum has been explored.

The cards include title, artist or culture, date, a short introduction, a detail to look for, and an official collection link. Titles, dates, and gallery numbers come from the Met Collection API and were checked on December 3, 2026. Artworks can move, so they may change. The introductions and observation prompts were written for this app.

## Achievements and records

Passport shows five kinds of achievements from the proposal. All of them are worked out from the saved check-ins, so progress carries over between visits.

- Museum Visit: check in anywhere at a museum (The Met, MoMA, the Guggenheim, Natural History).
- Exhibition Stamp: check in at 1, 10, 50, and 100 galleries.
- Museum Explorer: finish a museum's route (twelve galleries at The Met and MoMA, eight halls at Natural History).
- City Explorer: visit all four New York museums.
- Artwork Discovery: collect 1, 12, and all 32 cards.

Limited Exhibition (temporary exhibitions) is not built yet.

Records show the time at each museum, the artworks collected, and the galleries visited. Time at a museum is the time from the first to the last check-in there on the same day, added up over all days. A day with a single check-in counts as 0 minutes.

A collected card opens from Passport. It shows the title, artist, date, a short introduction, and a detail to look for in person. For the Natural History exhibits, the artist line says what the object is, such as a fossil skeleton or an iron meteorite.

The phone gives a short tap when a check-in is added.

## Accounts and online ranking

The ranking compares real users. In Passport, tap the person button (or "Sign in to join the ranking") to create an account with a name, an email, and a password, or to sign in. After that, Passport shows three rankings: artworks collected, galleries visited, and time in museums. Your own row is highlighted, and the top three places are circled. Pull down on a ranking to load it again.

Accounts use Firebase Authentication (email and password), and the ranking is stored in Cloud Firestore. The app does not add the Firebase package. It sends plain HTTPS requests with `URLSession` and reads the JSON answers with `Codable`:

- Sign up and sign in go to the Identity Toolkit REST endpoints. The answer has a user id, a token that works for one hour, and a longer token that gets a new one.
- Each user has one record, `users/<user id>`, with four fields: name, artworks, galleries, and minutes. The app saves it when Passport or a ranking opens, then loads everyone's records and sorts them.

What is stored online is only the name and the three numbers. The email and password stay with Firebase Authentication and are not in the ranking records. The password is never saved on the phone. The database rules let any signed-in user read the ranking, and let a user write only their own record, with a name of at most 30 characters.

Things to know:

- The app works without an account. Check-ins, stamps, achievements, and records never need the internet.
- Check-ins stay on the phone. Signing in on another phone shows the same name but starts with that phone's check-ins.
- The numbers are sent by the app, so they are not verified by a server.
- The key in `AccountStore.swift` only names the Firebase project. Access is controlled by sign-in and the database rules, not by keeping the key secret.
- The saved sign-in token is kept in UserDefaults to keep the code short. A shipped app would keep it in the Keychain.

## Real museum maps

| Museum | Map included in the app | Check-in scope |
| --- | --- | --- |
| The Met | G, 1, 1M, 2, 3, 4, 5; official map geometry drawn on MapKit | All 440 numbered galleries; a twelve-gallery route earns the stamp |
| MoMA | Official floor drawings for Floors 1–6, with gallery shapes from the same SVG files drawn on top | All 72 galleries and gallery areas; a twelve-gallery route earns the stamp |
| Guggenheim | Original visitor map from the September 2026–January 2027 guide | One museum check-in; the official drawing is a building section |
| Natural History | The Lower Level and Floors 1–4 from the museum's printable map (September 2026 edition), with eight hall outlines traced over them | Eight halls; checking in all of them earns the stamp |

The Met floors are drawn with MapKit on the real city map, so they stay sharp at every zoom level and line up with Fifth Avenue and Central Park. The camera stays near the Met. MoMA, the Guggenheim, and Natural History use their official map pictures with pinch to zoom. Route galleries have a black outline and checked-in galleries turn black. MoMA's map opens zoomed in to the galleries because its pictures are wide; the Natural History floors are square and open whole.

Every Met gallery shows its official name from the Met's public map, such as "Greek Art: Sixth Century B.C." for Gallery 154. Names were saved on December 3, 2026; some are seasonal and will change.

Map versions, original drawings, geometry notes, attribution, and artwork references are documented in [MapSources/README.md](MapSources/README.md). These are saved map editions, not a live record of closures.

## Files

- `MuseumData.swift`: museum entries, the Met and MoMA routes (twelve galleries each) with their artwork cards, and the Natural History route (eight halls) with its exhibit cards.
- `FloorMapData.swift`: loads the saved floors, galleries, and background shapes from JSON.
- `MetMapView.swift`: draws the Met floors on an `MKMapView` with `MKPolygon` overlays, shows gallery numbers and facility icons, and finds the tapped gallery.
- `FloorMapCanvas.swift`: shows the MoMA, Guggenheim, and Natural History map pictures in a `UIScrollView` with pinch to zoom, draws the gallery shapes with `CAShapeLayer`, and finds the tapped gallery.
- `MapSources/build_moma_map.py`: the script that reads MoMA's gallery shapes from the official SVG files. It is not part of the app.
- `MapSources/render_amnh_map.swift`: the script that turns the floor pages of the Natural History museum's printable map into pictures. It is not part of the app.
- `MapSources/build_amnh_map.py`: the script that adds the Natural History floors and the eight hall outlines to the map data. It is not part of the app.
- `MapSources/build_met_map.py`: the script that made the Met map data from the official geometry. It is not part of the app.
- `MuseumView.swift`: the museum page (floor picker, map, gallery list) and the gallery sheet.
- `PassportStore.swift`: the list of check-ins, stamp rules, and local JSON storage.
- `CityMapView.swift`: the full-screen notebook map, pins, places sidebar, and arrival card.
- `LocationModel.swift`: location updates and the check for a nearby place.
- `NotebookStyle.swift`: the paper and ink colors, the handwriting font, and the grid.
- `NotebookParts.swift`: the small drawn pieces of the Passport notebook: pen lines, tape, the stamp, the tick box, the receipt edge, and the album card.
- `PassportView.swift`: the Passport notebook and its pages: stamps, achievements, records, ranking links, artwork cards, and check-in history.
- `Achievements.swift`: works out achievements, counts, and time at each museum from the check-ins.
- `Assets.xcassets`: the app icon, a museum stamp on a notebook page in the same paper and ink colors as the map.
- `IconSource/make_icon.swift`: the script that draws the icon with Core Graphics shapes. It is not part of the app.
- `RankingView.swift`: the ranking page.
- `AccountStore.swift`: sign up, sign in, sign out, saving your numbers, and loading the ranking, with `URLSession`.
- `AccountView.swift`: the sign-in and create-account form.

The Met map builds on MapKit from class. It uses `MKMapView` through `UIViewRepresentable`, with `MKPolygon` overlays, `MKPolygonRenderer` for their colors, and annotations for gallery numbers and icons. The city map uses SwiftUI's `Map` with `MapReader`. The picture maps use `UIViewRepresentable` and `UIScrollView`. These are supplementary topics beyond the class examples. The layout follows the idea of Apple's [Displaying an Indoor Map](https://developer.apple.com/documentation/mapkit/displaying-an-indoor-map) sample (indoor shapes drawn over MapKit), but no code from it is used.

The Met map first used SwiftUI's `Map` with `MapPolygon`. On iOS 27 the old floor's shapes stayed on screen after switching floors, and rebuilding the map to fix that made the camera jump away from the museum. With `MKMapView` the app removes and adds the floor's overlays itself, and the camera is never touched.

## Validation

On November 20, 2026 the redesigned app was built and tested in the iPhone Simulator: opening The Met from Explore, selecting Gallery 131 from the list, checking in, seeing the gallery fill on the map, switching to Floor 2, and keeping progress after relaunch. Passport showed the gallery count, the Sphinx artwork card, and the check-in time.

A later round the same day covered the MapKit version: Floors 1 and 2 lining up with MapKit's own building outline and the entrance fountains, tapping Gallery 153 on the map, choosing European Armor from the list and flying to it, gallery numbers appearing when close, zooming out to see the Met next to the Reservoir, and the MoMA picture map still opening.

On December 3, 2026 the twelve-gallery route, the facility icons, and the new label rule were checked in the Simulator: the route list and Passport show 12 galleries, a new route gallery (111) opens with its artwork, the overview shows numbers only for big rooms, and switching to Floor 2 redraws the floor.

The redesign changed the saved data format, so progress saved by the earlier version is not shown.

Later on December 3 the MoMA galleries and the Met gallery names were checked in the Simulator: MoMA opens on Floor 5 zoomed in to the galleries, the route list opens Gallery 501 with The Starry Night, checking in turns the gallery black, tapping Gallery 516 on the picture opens it, and a Met gallery shows its official name. Passport lists both museums' artwork cards and names each check-in by museum and gallery.

On December 4, 2026 the notebook map, sidebar, and arrival card were checked in the Simulator with simulated locations: at 370 Jay Street the card offers a check-in, at The Met it opens the galleries, the sidebar shows distances, and the pins follow the map when it is dragged.

Also on December 4, after a report that the Met map left the museum when switching floors on the iPhone, the Met map was rewritten with `MKMapView`. In the Simulator: after dragging the map and switching floors six times quickly, the map stayed in place and showed the right floor; choosing a gallery from the list moved the camera to it; tapping a gallery on the map opened it; and checking in turned it black.

Later on December 4 the achievements were checked in the Simulator: Passport showed 4 of 13 achievements with progress for the rest, the records and the three ranking rows, the ranking page with "You" in fourth place among the sample visitors, and a collected artwork card with its introduction.

On December 4 the account pages were also checked in the Simulator: the sign-in and create-account forms, the Passport ranking rows when signed out and signed in, and the message shown when the server refuses a request. A request to the database without signing in was refused, as the rules intend. Creating a real account, signing in, and seeing two users in the ranking still have to be tested on an iPhone.

On December 11, 2026 a classmate tested the app from the repository and sent feedback. She created an account and saw herself in the ranking, which was the first test of the accounts by another person. Two changes came from her notes:

- The route list showed all twelve galleries whatever floor was picked, so the Floor 2 galleries were hidden below the first five. The list now shows only the route galleries on the picked floor, or a line saying there are none.
- The circles beside the gallery names looked like checkboxes but could not be tapped on their own. A checked-in gallery now shows a check mark, and each row has an arrow to show that it opens the gallery.

Both were checked in the Simulator on The Met: Floor 1 lists five galleries, Floor 2 lists seven, Floor 3 says there are no route galleries, and tapping a row opens the gallery and moves the map to it.

Later on December 11 the American Museum of Natural History was added and checked in the Simulator: its pin opens the museum page on Floor 1, tapping the Ocean Life hall on the map opens the Blue Whale card, checking in turns the hall dark and adds a check mark in the list, Floor 4 lists the two dinosaur halls, the Lower Level shows its plan with no route halls, and Passport shows 4 stamps to earn, 15 achievements, and the new card. The pin names on the city map no longer cover each other. The app was also installed and opened on an iPhone. The tap on check-in cannot be felt in the Simulator and still needs a check on the phone.

Also on December 11 Passport was redrawn as a notebook and checked in the Simulator: swiping and the arrows turn the seven pages, tapping the Guggenheim stamp opens the museum, checking in there fills the stamp and ticks the achievement, a collected card opens its card page, the Natural History album shows one card and seven empty frames, and the diary shows twelve check-ins on its page. The page stays paper-colored when the phone is in dark mode. The ranking page was only checked signed out, where it shows its message; the rows with real users still need a check on an iPhone.

Still to test on an iPhone: switching Met floors after moving the map, the arrival card at a real place, direct taps on small galleries, pinch and drag on both kinds of map, the Guggenheim check-in, the Natural History halls, the tap on check-in, larger text, and VoiceOver.

The [Week 12 Wiki draft](Week12-Wiki.md) summarizes progress for class. The [demo guide](Demo-Guide.md) includes a short walkthrough and an iPhone checklist.

## Proposal and future work

The original [GitHub Wiki proposal](https://github.com/molab-itp/content-2026-ima/wiki/02%E2%80%90Johnny#final-project-proposal) calls for three city entries, one interactive museum, five checkpoints, and three artworks. This version started from that scope. The route has since grown to twelve galleries with one artwork each, check-ins are manual, and every numbered Met gallery can be checked in. [Wiki-Proposal.md](Wiki-Proposal.md) is a local proposal draft; [Design-Review.md](Design-Review.md) describes the earlier prototype.

Next steps include more peer feedback, real-device map tests, fuller gallery introductions, and deciding whether to bring back NFC. A gallery route for the Guggenheim, temporary exhibitions (Limited Exhibition achievements), and saving check-ins to the account remain future extensions.

## Code references

- [Apple: MapKit for SwiftUI](https://developer.apple.com/documentation/mapkit/mapkit-for-swiftui)
- [Apple: MKMapView](https://developer.apple.com/documentation/mapkit/mkmapview)
- [Apple: MKPolygonRenderer](https://developer.apple.com/documentation/mapkit/mkpolygonrenderer)
- [Apple: MapReader](https://developer.apple.com/documentation/mapkit/mapreader)
- [Apple: CLLocationManager](https://developer.apple.com/documentation/corelocation/cllocationmanager)
- [Apple: blendMode](https://developer.apple.com/documentation/swiftui/view/blendmode(_:))
- [Apple: Displaying an Indoor Map](https://developer.apple.com/documentation/mapkit/displaying-an-indoor-map)
- [Apple: UIScrollView](https://developer.apple.com/documentation/uikit/uiscrollview)
- [Apple: UIViewRepresentable](https://developer.apple.com/documentation/swiftui/uiviewrepresentable)
- [Apple: JSONEncoder](https://developer.apple.com/documentation/foundation/jsonencoder)
- [Apple: CGContext](https://developer.apple.com/documentation/coregraphics/cgcontext)
- [Apple: CGPDFPage](https://developer.apple.com/documentation/coregraphics/cgpdfpage)
- [Apple: sensoryFeedback](https://developer.apple.com/documentation/swiftui/view/sensoryfeedback(trigger:_:))
- [Apple: PageTabViewStyle](https://developer.apple.com/documentation/swiftui/pagetabviewstyle), for the Passport pages
- [Apple: Shape](https://developer.apple.com/documentation/swiftui/shape) and [Path](https://developer.apple.com/documentation/swiftui/path), for the pen lines and the receipt edge
- [AMNH permanent exhibitions](https://www.amnh.org/exhibitions/permanent)
- [Apple: URLSession](https://developer.apple.com/documentation/foundation/urlsession)
- [Firebase Auth REST API](https://firebase.google.com/docs/reference/rest/auth)
- [Cloud Firestore REST API](https://firebase.google.com/docs/firestore/use-rest-api)
- [Firestore security rules](https://firebase.google.com/docs/firestore/security/get-started)
- [The Met Collection API](https://metmuseum.github.io/)
- [MoMA collection data](https://github.com/MuseumofModernArt/collection) (CC0)
- [Apple: CAShapeLayer](https://developer.apple.com/documentation/quartzcore/cashapelayer)
