# Museum Passport

Museum Passport is a SwiftUI iPhone project for exploring museums and keeping a personal record of visits. The city collection contains The Met, MoMA, and the Guggenheim in New York.

Open [MuseumPassport.xcodeproj](MuseumPassport.xcodeproj) in Xcode and run the MuseumPassport scheme. The minimum target is iOS 17. There are no third-party app packages. Choose your development team under Signing & Capabilities when running on an iPhone.

## Current experience

1. Open Explore. The city map fills the screen and looks like a notebook page. Tap The Met's pin, or tap the list button to slide in the places sidebar and choose it there.
2. The museum page opens on the real city map with the Met's floor plan drawn on top, at its true location on Fifth Avenue.
3. Switch floors with the picker at the top. Pinch and drag to move around the map. Big galleries show their numbers first, and smaller ones appear as you zoom in. Black icons mark restrooms, places to eat, shops, coat checks, and tickets.
4. Tap any gallery on the map. The twelve route galleries are gray and are also listed below the map; the list switches the map to the right floor.
5. Tap "Check in here". The gallery turns black on the map. Route galleries also get a check mark in the list.
6. Open Passport to see stamps, artwork cards, and every check-in with its date and time.

All check-ins are manual and saved locally. A check-in can be undone from the gallery sheet. Location is optional. With it, the sidebar shows the distance to each place, and an arrival card appears when you are within 150 meters of one. NFC is deferred. There is no live ranking, automatic attendance verification, or automatic temporary-exhibition feed.

The interface uses system lists, navigation titles, and a segmented picker. There is one tab for exploring and one for the passport.

The idea of selecting a gallery on the map and seeing it highlighted came from [Curate](https://github.com/brentnettles/Curate). The behavior is written in Swift using this project's own map geometry and progress data; Curate's source code and SVG assets are not bundled in this app.

## Arrival prompt

While the app is open, it keeps reading your location. When you come within 150 meters of a place, a card on the map says "You have arrived at" with the place's name. For The Met and MoMA the card opens the gallery map. For the Guggenheim and 370 Jay Street it checks you in. Closing the card keeps it closed for that place.

370 Jay Street in Brooklyn is on the map to show the arrival prompt in class. It has no indoor map and does not count as a museum stamp.

The 150 meters allow for GPS error near tall buildings. The prompt only shows that you are near the building; it cannot tell which gallery you are in.

## Notebook look

The city map page is styled as a notebook: cream paper, raw umber ink, a faint grid, and the Noteworthy handwriting font. The map is turned gray, darkened, and given more contrast, then tinted with a screen blend (ink) and a multiply blend (paper). Pins and text boxes are drawn on top of the tinted map so their text stays black. The museum pages and Passport keep the system look.

## Stamps and artwork cards

- The Met: all 440 numbered galleries on the map can be checked in. Checking in the twelve route galleries earns the Met stamp: 111, 131, 154, 371, and 700 on Floor 1, and 614, 616, 638, 760, 771, 819, and 822 on Floor 2. The museum page also counts all checked-in galleries.
- MoMA: all 72 galleries and gallery areas on its floor maps can be checked in. Checking in the twelve route galleries earns the MoMA stamp: 501, 502, 503, 506, 513, 515, 517, and 521 on Floor 5, and 402, 408, 412, and 420 on Floor 4. Each has an artwork card, such as The Starry Night (501) and Campbell's Soup Cans (412).
- The Guggenheim does not have gallery check-ins yet, so one check-in on the museum page earns its stamp.
- Every route gallery has an artwork card, such as the Sphinx of Hatshepsut (131), William the hippopotamus (111), and Wheat Field with Cypresses (822). The card appears in Passport after checking in to that gallery.

Earning the Met stamp means the twelve-gallery route is complete; it does not mean the entire museum has been explored.

The cards include title, artist or culture, date, an observation prompt, and an official collection link. Titles, dates, and gallery numbers come from the Met Collection API and were checked on December 3, 2026. Artworks can move, so they may change. The observation prompts were written for this app.

## Real museum maps

| Museum | Map included in the app | Check-in scope |
| --- | --- | --- |
| The Met | G, 1, 1M, 2, 3, 4, 5; official map geometry drawn on MapKit | All 440 numbered galleries; a twelve-gallery route earns the stamp |
| MoMA | Official floor drawings for Floors 1–6, with gallery shapes from the same SVG files drawn on top | All 72 galleries and gallery areas; a twelve-gallery route earns the stamp |
| Guggenheim | Original visitor map from the September 2026–January 2027 guide | One museum check-in; the official drawing is a building section |

The Met floors are drawn with MapKit on the real city map, so they stay sharp at every zoom level and line up with Fifth Avenue and Central Park. The camera stays near the Met. MoMA and the Guggenheim use their official map pictures with pinch to zoom. On MoMA, route galleries have a black outline, checked-in galleries turn black, and the map opens zoomed in to the galleries.

Every Met gallery shows its official name from the Met's public map, such as "Greek Art: Sixth Century B.C." for Gallery 154. Names were saved on December 3, 2026; some are seasonal and will change.

Map versions, original drawings, geometry notes, attribution, and artwork references are documented in [MapSources/README.md](MapSources/README.md). These are saved map editions, not a live record of closures.

## Files

- `MuseumData.swift`: museum entries and the Met and MoMA routes, twelve galleries each, with their artwork cards.
- `FloorMapData.swift`: loads the saved floors, galleries, and background shapes from JSON.
- `MetMapView.swift`: draws the Met floors on an `MKMapView` with `MKPolygon` overlays, shows gallery numbers and facility icons, and finds the tapped gallery.
- `FloorMapCanvas.swift`: shows the MoMA and Guggenheim map pictures in a `UIScrollView` with pinch to zoom, draws MoMA's gallery shapes with `CAShapeLayer`, and finds the tapped gallery.
- `MapSources/build_moma_map.py`: the script that reads MoMA's gallery shapes from the official SVG files. It is not part of the app.
- `MapSources/build_met_map.py`: the script that made the Met map data from the official geometry. It is not part of the app.
- `MuseumView.swift`: the museum page (floor picker, map, gallery list) and the gallery sheet.
- `PassportStore.swift`: the list of check-ins, stamp rules, and local JSON storage.
- `CityMapView.swift`: the full-screen notebook map, pins, places sidebar, and arrival card.
- `LocationModel.swift`: location updates and the check for a nearby place.
- `NotebookStyle.swift`: the paper and ink colors, the handwriting font, and the grid.
- `PassportView.swift`: stamps, artwork cards, and check-in history.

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

Still to test on an iPhone: switching Met floors after moving the map, the arrival card at a real place, direct taps on small galleries, pinch and drag on both kinds of map, the Guggenheim check-in, larger text, and VoiceOver.

The [Week 12 Wiki draft](Week12-Wiki.md) summarizes progress for class. The [demo guide](Demo-Guide.md) includes a short walkthrough and an iPhone checklist.

## Proposal and future work

The original [GitHub Wiki proposal](https://github.com/molab-itp/content-2026-ima/wiki/02%E2%80%90Johnny#final-project-proposal) calls for three city entries, one interactive museum, five checkpoints, and three artworks. This version started from that scope. The route has since grown to twelve galleries with one artwork each, check-ins are manual, and every numbered Met gallery can be checked in. [Wiki-Proposal.md](Wiki-Proposal.md) is a local proposal draft; [Design-Review.md](Design-Review.md) describes the earlier prototype.

Next steps include peer feedback, real-device map tests, fuller gallery introductions, and deciding whether to bring back NFC. A gallery route for the Guggenheim, temporary exhibitions, and public rankings remain future extensions.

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
- [The Met Collection API](https://metmuseum.github.io/)
- [MoMA collection data](https://github.com/MuseumofModernArt/collection) (CC0)
- [Apple: CAShapeLayer](https://developer.apple.com/documentation/quartzcore/cashapelayer)
