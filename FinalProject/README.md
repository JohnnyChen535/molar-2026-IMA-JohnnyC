# Museum Passport

Museum Passport is a SwiftUI iPhone project for exploring museums and keeping a personal record of visits. The city collection contains The Met, MoMA, and the Guggenheim in New York.

Open [MuseumPassport.xcodeproj](MuseumPassport.xcodeproj) in Xcode and run the MuseumPassport scheme. The minimum target is iOS 17. There are no third-party app packages. Choose your development team under Signing & Capabilities when running on an iPhone.

## Current experience

1. Open Explore and select The Met, from the list or from its pin on the city map.
2. The museum page opens on the real city map with the Met's floor plan drawn on top, at its true location on Fifth Avenue.
3. Switch floors with the picker at the top. Pinch and drag to move around the map. Gallery numbers appear when you zoom in close.
4. Tap any gallery on the map. The five route galleries are gray and are also listed below the map; the list switches the map to the right floor.
5. Tap "Check in here". The gallery turns black on the map. Route galleries also get a check mark in the list.
6. Open Passport to see stamps, artwork cards, and every check-in with its date and time.

All check-ins are manual and saved locally. A check-in can be undone from the gallery sheet. Location is optional and only shows approximate distance. NFC is deferred. There is no live ranking, automatic attendance verification, or automatic temporary-exhibition feed.

The interface uses system lists, navigation titles, and a segmented picker. There is one tab for exploring and one for the passport.

The idea of selecting a gallery on the map and seeing it highlighted came from [Curate](https://github.com/brentnettles/Curate). The behavior is written in Swift using this project's own map geometry and progress data; Curate's source code and SVG assets are not bundled in this app.

## Stamps and artwork cards

- The Met: all 440 numbered galleries on the map can be checked in. Checking in the five route galleries (131, 371, 700, 760, 771) earns the Met stamp. The museum page also counts all checked-in galleries.
- MoMA and the Guggenheim do not have gallery check-ins yet, so one check-in on the museum page earns their stamp.
- Three galleries (131, 760, 771) have an artwork card. The card appears in Passport after checking in to that gallery.

Earning the Met stamp means the five-gallery route is complete; it does not mean the entire museum has been explored.

The cards include title, artist or culture, date, an observation prompt, and an official collection link. Gallery assignments were checked on November 13, 2026 and may change.

## Real museum maps

| Museum | Map included in the app | Check-in scope |
| --- | --- | --- |
| The Met | G, 1, 1M, 2, 3, 4, 5; official map geometry drawn on MapKit | All 440 numbered galleries; a five-gallery route earns the stamp |
| MoMA | Original official SVG floor drawings rendered for Floors 1–6 | One museum check-in; gallery check-ins are future work |
| Guggenheim | Original visitor map from the September 2026–January 2027 guide | One museum check-in; the official drawing is a building section |

The Met floors are drawn with MapKit on the real city map, so they stay sharp at every zoom level and line up with Fifth Avenue and Central Park. The camera stays near the Met. MoMA and the Guggenheim use their official map pictures with pinch to zoom.

Map versions, original drawings, geometry notes, attribution, and artwork references are documented in [MapSources/README.md](MapSources/README.md). These are saved map editions, not a live record of closures.

## Files

- `MuseumData.swift`: museum entries, the five Met galleries, and three artwork cards.
- `FloorMapData.swift`: loads the saved floors, galleries, and background shapes from JSON.
- `MetMapView.swift`: draws the Met floors on MapKit with `MapPolygon`, shows gallery numbers when zoomed in, and finds the tapped gallery with `MapReader`.
- `FloorMapCanvas.swift`: shows the MoMA and Guggenheim map pictures in a `UIScrollView` with pinch to zoom.
- `MapSources/build_met_map.py`: the script that made the Met map data from the official geometry. It is not part of the app.
- `MuseumView.swift`: the museum page (floor picker, map, gallery list) and the gallery sheet.
- `PassportStore.swift`: the list of check-ins, stamp rules, and local JSON storage.
- `CityMapView.swift` and `LocationModel.swift`: city pins and optional location requests.
- `PassportView.swift`: stamps, artwork cards, and check-in history.

The Met map builds on MapKit from class, plus `MapPolygon`, `MapReader`, `MapCamera`, and `MapCameraBounds`. The picture maps use `UIViewRepresentable` and `UIScrollView`. These are supplementary topics beyond the class examples. The layout follows the idea of Apple's [Displaying an Indoor Map](https://developer.apple.com/documentation/mapkit/displaying-an-indoor-map) sample (indoor shapes drawn over MapKit), but no code from it is used.

## Validation

On November 20, 2026 the redesigned app was built and tested in the iPhone Simulator: opening The Met from Explore, selecting Gallery 131 from the list, checking in, seeing the gallery fill on the map, switching to Floor 2, and keeping progress after relaunch. Passport showed the gallery count, the Sphinx artwork card, and the check-in time.

A later round the same day covered the MapKit version: Floors 1 and 2 lining up with MapKit's own building outline and the entrance fountains, tapping Gallery 153 on the map, choosing European Armor from the list and flying to it, gallery numbers appearing when close, zooming out to see the Met next to the Reservoir, and the MoMA picture map still opening.

The redesign changed the saved data format, so progress saved by the earlier version is not shown.

Still to test on an iPhone: direct taps on small galleries, pinch and drag, the MoMA and Guggenheim check-ins, larger text, and VoiceOver.

The [Week 12 Wiki draft](Week12-Wiki.md) summarizes progress for class. The [demo guide](Demo-Guide.md) includes a short walkthrough and an iPhone checklist.

## Proposal and future work

The original [GitHub Wiki proposal](https://github.com/molab-itp/content-2026-ima/wiki/02%E2%80%90Johnny#final-project-proposal) calls for three city entries, one interactive museum, five checkpoints, and three artworks. This version keeps that scope as its route, uses manual check-ins, and also lets every numbered Met gallery be checked in. [Wiki-Proposal.md](Wiki-Proposal.md) is a local proposal draft; [Design-Review.md](Design-Review.md) describes the earlier prototype.

Next steps include peer feedback, real-device map tests, fuller gallery introductions, and deciding whether to bring back NFC. Gallery routes for MoMA and the Guggenheim, temporary exhibitions, and public rankings remain future extensions.

## Code references

- [Apple: MapKit for SwiftUI](https://developer.apple.com/documentation/mapkit/mapkit-for-swiftui)
- [Apple: MapPolygon](https://developer.apple.com/documentation/mapkit/mappolygon)
- [Apple: MapReader](https://developer.apple.com/documentation/mapkit/mapreader)
- [Apple: Displaying an Indoor Map](https://developer.apple.com/documentation/mapkit/displaying-an-indoor-map)
- [Apple: UIScrollView](https://developer.apple.com/documentation/uikit/uiscrollview)
- [Apple: UIViewRepresentable](https://developer.apple.com/documentation/swiftui/uiviewrepresentable)
- [Apple: JSONEncoder](https://developer.apple.com/documentation/foundation/jsonencoder)
- [The Met Collection API](https://metmuseum.github.io/)
