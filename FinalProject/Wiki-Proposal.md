# Final Project Proposal

## Museum Passport

I want to make an iPhone app for discovering museums and collecting achievements through museum visits. The app acts as a digital passport, recording museums, exhibition areas, and selected artworks that a person has visited.

The main experience is: find a museum, start a visit, explore its exhibition areas, collect stamps, and review the visit. Progress can continue across multiple visits.

## Maps and Check-ins

A city map shows the museums included in the app's collection. Museums are marked as not visited, visited, or completed. Selecting a museum opens its information and floor map.

The floor map shows exhibition areas and their visited or unvisited status. Tapping an area opens its introduction and featured artworks. I would like visitors to hold their iPhone near an NFC checkpoint to collect a stamp. Location helps identify a nearby museum, while the checkpoint confirms a visit to a particular area.

A manual check-in would remain visibly marked as self-recorded. The design prototype simulates location and NFC; it does not read device location or real tags.

## Collection and Achievements

- Museum Visit: complete an entrance checkpoint.
- Exhibition Stamp: check in at an exhibition area.
- Museum Explorer: complete the required permanent-area route.
- City Explorer: visit every museum in a defined city collection.
- Artwork Discovery: visit a featured artwork checkpoint.
- Limited Exhibition: complete a temporary exhibition during its run.

Artwork cards include a short introduction and a detail to look for in person. Temporary exhibitions have separate stamps, so their arrival or closure does not remove an earned permanent-route achievement. A city collection has a defined list and version instead of promising every museum in a city.

## Visit Records and Rankings

Users explicitly start and end a visit. The record includes its date, elapsed time, and newly collected stamps. If someone forgets to end a visit, the app should ask them to review its ending time.

Future optional rankings could compare distinct museums, exhibition areas, and artworks collected. Verified checkpoints and self-recorded visits would be distinguished. Visit duration is mainly a personal record.

## First Version

- One city map with three museums.
- One museum with a complete demonstration route.
- Five exhibition areas and three collectible artworks.
- NFC check-ins, local progress, basic achievements, and visit history.

The current design uses New York as a working example. Its museum room layout and artwork cards are fictional demonstration content. A real museum and accurate route still need to be selected.

For the classroom presentation, NFC tags could be placed on cards representing exhibition areas. Additional cities, live temporary-exhibition updates, and public rankings are later extensions.

## Week-by-Week Work Plan

| Week | Planned work |
| --- | --- |
| Week10 — Nov. 6 | Develop the concept and initial proposal. |
| Week11 — Nov. 13 | Refine scope, review the clickable design with a classmate, choose a demonstration museum, and check NFC hardware and signing requirements. |
| Week12 — Nov. 20 | Build the city and museum pages, test a small real NFC example, and prepare local progress storage. |
| Nov. 27 — independent work | Connect exhibition check-ins, artwork cards, progress, and visit records into one complete route. |
| Week13 — Dec. 4 | Add completion achievements and test permission denial, unknown and duplicate tags, saved progress, and repeated visits. |
| Week14 — Dec. 11 | Fix remaining issues, prepare demonstration tags, and finish the presentation and wiki documentation. |

## Progress, Problems, Plans, and Questions

- Progress: the concept, first-version scope, page flow, and interactive design prototype are prepared. A native SwiftUI starter now includes a city map, sample floor map, manual check-ins, artwork collection, local progress, and visit records. The simulator build and model checks pass. NFC verification remains pending.
- Problems: indoor location uncertainty, access to accurate floor maps, exhibition changes, and the need for physical NFC checkpoints.
- Plans: review the prototype with a classmate and test NFC feasibility before expanding the app.
- Questions: Which museum is appropriate for the demonstration? Should a museum-completion badge accept manual records or require verified checkpoints?
- Peer feedback: not yet recorded. I still need to review the design with a classmate.
- Project tracking: the `FinalProject` folder in my existing course repository. Its GitHub link can be added after the files are pushed.

## References

- [Apple — Building an NFC Tag-Reader App](https://developer.apple.com/documentation/corenfc/building-an-nfc-tag-reader-app)
- [Apple — MapKit for SwiftUI](https://developer.apple.com/documentation/mapkit/mapkit-for-swiftui)
- [Apple — Location Accuracy](https://developer.apple.com/documentation/corelocation/cllocation/horizontalaccuracy)
- [The Metropolitan Museum of Art Collection API](https://metmuseum.github.io/)
- [NYC Open Data — Neighborhood Boundaries](https://data.cityofnewyork.us/City-Government/2020-Neighborhood-Tabulation-Areas-NTAs-/9nt8-h7nd)
