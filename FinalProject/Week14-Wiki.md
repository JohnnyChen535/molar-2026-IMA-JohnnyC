# Week 14 — JohnnyC

## Museum Passport

This is the final version of my museum passport app. It now has four museums in New York: The Met, MoMA, the Guggenheim, and the American Museum of Natural History. Three of them have a gallery route with cards to collect.

The Explore tab is a full-screen city map that looks like a notebook page, with cream paper, brown ink, and a handwriting font. Tapping a pin opens the museum. When I come within 150 meters of a place, a card says "You have arrived at" and offers to open the galleries or check in. I added 370 Jay Street as a place so I can show this in class.

The Met route grew from five galleries to twelve, and the map shows icons for restrooms, food, shops, and coat checks. MoMA has 72 galleries that can be tapped, read from its official floor drawings, and its own twelve-gallery route with artworks like The Starry Night. This week I added the Natural History museum. It uses the floor plans from the museum's printable map, and I traced eight famous halls over them, such as Ocean Life with the Blue Whale and the dinosaur halls with Tyrannosaurus rex. Each hall has an exhibit card with facts from the museum's website.

Passport is now a notebook too. Its pages turn left and right, and each page is drawn in its own way: ink stamps for the museums, a checklist with pen ticks for the achievements, a receipt for the records, albums with taped-in cards, and a diary for the check-ins. There are five kinds of achievements from my proposal, like Museum Visit, Museum Explorer, and Artwork Discovery. All of them are counted from the saved check-ins, so nothing extra is stored. The records show the time at each museum and how many cards and galleries I have.

I also added accounts and an online ranking. A user can create an account with a name, email, and password, and the ranking compares the real users by artworks, galleries, and time. I used Firebase for this, but without the Firebase package. The app sends JSON with `URLSession`, the same way as the class examples that load data from the web. The app still works with no account and no internet.

A classmate tested the app from my repository and sent feedback. She could not find the Floor 2 galleries of the Met route, because the list showed all twelve galleries on every floor. Now the list follows the floor picker. She also thought the circles next to the gallery names were checkboxes, so I replaced them with a check mark and an arrow. She created an account and saw herself in the ranking, which was the first test of the accounts by another person.

Last, I made an app icon, a museum stamp on a notebook page, drawn with a small Core Graphics script. The phone also gives a short tap when a check-in is added.

Project: [Museum Passport](https://github.com/JohnnyChen535/molar-2026-IMA-JohnnyC/tree/main/FinalProject)

## Notes

- What I covered: MapKit, Core Location, `Codable` with `UserDefaults`, loading and sending JSON with `URLSession`, `async` and `await`, lists, sheets, and navigation.
- Swift syntax I am focusing on: structs, arrays and dictionaries, for loops, `if let`, computed properties, `@Observable` classes, `async` functions, and `do` / `catch`.
- Supplementary topics: `MKMapView` through `UIViewRepresentable` with `MKPolygon` overlays for the Met floors; `UIScrollView` and `CAShapeLayer` for the picture maps; blend modes for the notebook map; the Firebase Auth and Firestore REST APIs; Core Graphics for the app icon and for turning the Natural History map PDF into pictures; `sensoryFeedback` for the tap on check-in; a paging `TabView` and custom `Shape`s for the Passport notebook.
- Changes I tried: a notebook style for the city map and then for Passport; Passport as one long scrolling page first, then as pages that turn left and right; an arrival card based on distance; achievements counted from check-ins instead of stored; sample visitors in the ranking first, then real accounts; a route list that follows the floor picker; pin names on different sides so the three museums around Central Park do not cover each other.
- Problems or questions: With SwiftUI's `Map`, the old floor's shapes stayed on screen after switching floors on iOS 27, and rebuilding the map made the camera jump away from the museum. Rewriting the Met map with `MKMapView` fixed both. GitHub sent a warning about the Firebase key in my code. I learned that this key only names the project, and the sign-in and database rules are what protect the data. The Natural History map has no hall shapes that a program can read, so I traced the eight halls by hand.
- Testing: In the Simulator I checked every new part: the arrival card with simulated locations, switching Met floors quickly, the achievements, the sign-in form and its error messages, the route list on each floor, and the Natural History halls on the map and in Passport. A classmate tested the accounts and the ranking on her own. The app runs on my iPhone. The Natural History halls and the tap on check-in still need a walk-through on the phone.
- Next steps: A gallery route for the Guggenheim, temporary exhibitions, saving check-ins to the account so they move to a new phone, and maybe NFC check-ins.
- Feedback question: Do the achievements and the ranking make you want to visit more galleries, or is the passport enough by itself?

References: [MapKit for SwiftUI](https://developer.apple.com/documentation/mapkit/mapkit-for-swiftui), [MKMapView](https://developer.apple.com/documentation/mapkit/mkmapview), [CLLocationManager](https://developer.apple.com/documentation/corelocation/cllocationmanager), [URLSession](https://developer.apple.com/documentation/foundation/urlsession), [Firebase Auth REST API](https://firebase.google.com/docs/reference/rest/auth), [Cloud Firestore REST API](https://firebase.google.com/docs/firestore/use-rest-api), [The Met Collection API](https://metmuseum.github.io/), [MoMA collection data](https://github.com/MuseumofModernArt/collection), and [AMNH permanent exhibitions](https://www.amnh.org/exhibitions/permanent).
