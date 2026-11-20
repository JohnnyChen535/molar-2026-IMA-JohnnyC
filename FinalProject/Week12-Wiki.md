# Week 12 — JohnnyC

## Museum Passport

I am continuing my final project, a museum passport app. The city map includes The Met, MoMA, and the Guggenheim. For the first version, I am focusing on one interactive museum: The Met, with five gallery check-ins and three artwork cards.

The app uses real museum maps with their original proportions. The Met map uses room boundaries from its official map. MoMA uses its official floor drawings, and the Guggenheim uses the building section from its visitor guide. Map sources and saved editions are listed in the project.

This week I redesigned the app because the earlier version had too many steps and the map was too small. Before, the user had to start a visit, open the floor maps, and then find a gallery under several filters. Now the museum page opens directly on the map, zoomed in to the galleries that can be checked in. The user taps a gallery on the map or in the list and checks in with one button. The gallery turns black on the map.

Checking in all five Met galleries earns the Met stamp. MoMA and the Guggenheim do not have gallery check-ins yet, so they use one check-in on the museum page. The Passport tab shows stamps, artwork cards, and a list of check-ins with the date and time. Check-ins are manual for now, and NFC is postponed.

After that, I made every gallery on the Met map clickable, not only the five route galleries. The official map data has 440 numbered galleries, so I wrote a small script that turns them into my map data. Then I moved the Met map onto MapKit. My map data used rotated tile units from the official map, so the script turns them back into latitude and longitude. Now each floor is drawn with `MapPolygon` on the real city map, in the right place on Fifth Avenue. It stays sharp when zoomed in, and gallery numbers appear when you get close. The five route galleries are gray and still earn the Met stamp.

I also simplified the look. I removed the custom fonts, small labels, and cards, and used system lists and a segmented picker for floors. The app now has two tabs instead of three.

I used [Curate](https://github.com/brentnettles/Curate) as a reference for selecting a gallery on the map and highlighting it. I wrote this in Swift with my own room boundaries and progress data.

I track the project in the `FinalProject` folder of my course repository. The source code, map sources, and documentation are kept together.

Project: [Museum Passport](https://github.com/JohnnyChen535/molar-2026-IMA-JohnnyC/tree/main/FinalProject)

## Notes

- What I covered: MapKit, local progress storage with `Codable`, museum floor maps, gallery selection, and a check-in history.
- Swift syntax I am focusing on: structs, arrays, for loops, `@Observable`, `Codable`, `if let`, and closures used for selection callbacks.
- Supplementary topics: `MapPolygon` draws each gallery on MapKit, `MapReader` turns a tap into a coordinate, and a simple ray-casting loop finds which gallery contains it. `MapCameraBounds` keeps the map near the Met. The MoMA and Guggenheim pictures still use `UIViewRepresentable` and `UIScrollView`.
- Changes I tried: Removing "Start visit / End visit", the filters, and the search; putting the map at the top of the museum page; zooming the map to the galleries; making a check-in one tap; merging the visit history into Passport; making all 440 Met galleries clickable; and drawing the Met map on MapKit instead of a picture.
- Problems or questions: The old map pictures got blurry when zoomed, and floors 3–5 were tiny in a big empty picture. Drawing the floors on MapKit fixed both. The hardest part was finding how the official coordinates were rotated (61 degrees) so they could go back to latitude and longitude. Small rooms are still hard to tap without zooming, and a few tiny rooms have overlapping numbers.
- Testing: In the Simulator I checked in Gallery 131 from the list, saw it fill on the map, switched to Floor 2, and relaunched the app to confirm the progress was saved. After moving to MapKit I checked that the floor plan lines up with MapKit's building outline, tapped Gallery 153 on the map, and chose a gallery from the list to fly the map to it. Direct room taps, pinch gestures, and the MoMA and Guggenheim check-ins still need testing on an iPhone.
- Next steps: Test on an iPhone, collect feedback on the new flow, and improve the gallery introductions.
- Feedback question: Is it clear which rooms can be checked in, and which rooms have already been visited?

References: [MapKit for SwiftUI](https://developer.apple.com/documentation/mapkit/mapkit-for-swiftui), [MapPolygon](https://developer.apple.com/documentation/mapkit/mappolygon), [MapReader](https://developer.apple.com/documentation/mapkit/mapreader), [Displaying an Indoor Map](https://developer.apple.com/documentation/mapkit/displaying-an-indoor-map), [UIScrollView](https://developer.apple.com/documentation/uikit/uiscrollview), and [The Met Collection API](https://metmuseum.github.io/).
