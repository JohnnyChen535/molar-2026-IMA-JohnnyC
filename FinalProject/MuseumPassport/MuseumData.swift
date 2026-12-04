import Foundation

struct Museum: Identifiable, Hashable {
    let id: String
    let name: String
    let neighborhood: String
    let latitude: Double
    let longitude: Double
    let guideURL: String
}

struct ExhibitionArea: Identifiable {
    let id: String
    let museumID: String
    let name: String
    let floor: String
    let introduction: String
    let artwork: String?
    let observation: String?
    let artist: String?
    let date: String?
    let artworkSource: String?
}

enum MuseumData {
    // Approximate city pins. Official maps open in the browser.
    static let museums = [
        Museum(id: "met", name: "The Met", neighborhood: "Upper East Side",
               latitude: 40.7794, longitude: -73.9632, guideURL: "https://maps.metmuseum.org/"),
        Museum(id: "moma", name: "MoMA", neighborhood: "Midtown",
               latitude: 40.7614, longitude: -73.9776, guideURL: "https://www.moma.org/visit/guide/map"),
        Museum(id: "guggenheim", name: "Guggenheim", neighborhood: "Upper East Side",
               latitude: 40.7830, longitude: -73.9590, guideURL: "https://www.guggenheim.org/plan-your-visit")
    ]

    // The Met route. Gallery numbers follow the official Met map.
    // Artwork titles, dates, and gallery numbers come from the Met Collection API,
    // checked on December 3, 2026. The observation prompts are my own.
    // https://metmuseum.github.io/
    static let areas = [
        ExhibitionArea(id: "met-131", museumID: "met", name: "The Temple of Dendur", floor: "Floor 1",
                       introduction: "Gallery 131 in the Egyptian Art galleries.",
                       artwork: "Sphinx of Hatshepsut",
                       observation: "Look at how the human face and lion’s body are joined.",
                       artist: "Ancient Egyptian", date: "ca. 1473–1458 BCE",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/544442"),
        ExhibitionArea(id: "met-111", museumID: "met", name: "Egyptian Art 111", floor: "Floor 1",
                       introduction: "Gallery 111 in the Egyptian Art galleries.",
                       artwork: "Hippopotamus (“William”)",
                       observation: "Find the river plants painted on his body. Why would they be there?",
                       artist: "Ancient Egyptian", date: "ca. 1961–1878 B.C.",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/544227"),
        ExhibitionArea(id: "met-154", museumID: "met", name: "Greek and Roman Art 154", floor: "Floor 1",
                       introduction: "Gallery 154 in the Greek and Roman Art galleries.",
                       artwork: "Marble statue of a kouros (youth)",
                       observation: "Compare his straight pose with the Egyptian statues you saw earlier.",
                       artist: "Greek, Attic", date: "ca. 590–580 BCE",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/253370"),
        ExhibitionArea(id: "met-371", museumID: "met", name: "European Armor", floor: "Floor 1",
                       introduction: "Gallery 371. Compare armor made for movement and armor made for protection.",
                       artwork: "Armor",
                       observation: "Look at the joints. How could a person bend an arm or a knee in this?",
                       artist: "Northern German", date: "ca. 1560–65",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/22270"),
        ExhibitionArea(id: "met-700", museumID: "met", name: "Engelhard Court", floor: "Floor 1",
                       introduction: "Gallery 700 in the American Wing. Look at how the building frames the sculpture.",
                       artwork: "Diana",
                       observation: "Walk around her. From which side does the bow look most balanced?",
                       artist: "Augustus Saint-Gaudens", date: "1892–93, cast 1928",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/11998"),
        ExhibitionArea(id: "met-614", museumID: "met", name: "European Paintings 614", floor: "Floor 2",
                       introduction: "Gallery 614 in the European Paintings galleries.",
                       artwork: "Young Woman with a Water Pitcher",
                       observation: "Follow the light from the window. Which things does it touch first?",
                       artist: "Johannes Vermeer", date: "ca. 1662",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/437881"),
        ExhibitionArea(id: "met-616", museumID: "met", name: "European Paintings 616", floor: "Floor 2",
                       introduction: "Gallery 616 in the European Paintings galleries.",
                       artwork: "Aristotle with a Bust of Homer",
                       observation: "Look at his hands. One rests on the bust, the other on a gold chain.",
                       artist: "Rembrandt", date: "1653",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/437394"),
        ExhibitionArea(id: "met-638", museumID: "met", name: "European Paintings 638", floor: "Floor 2",
                       introduction: "Gallery 638 in the European Paintings galleries.",
                       artwork: "The Harvesters",
                       observation: "Count how many different things people are doing in the field.",
                       artist: "Pieter Bruegel the Elder", date: "1565",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/435809"),
        ExhibitionArea(id: "met-760", museumID: "met", name: "Exploration and Excavation", floor: "Floor 2",
                       introduction: "Gallery 760 in the American Wing.",
                       artwork: "Washington Crossing the Delaware",
                       observation: "Follow the diagonal lines. Where do they lead your eye?",
                       artist: "Emanuel Leutze", date: "1851",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/11417"),
        ExhibitionArea(id: "met-771", museumID: "met", name: "Gilded Age Portraiture", floor: "Floor 2",
                       introduction: "Gallery 771 in the American Wing. Portraits use pose and clothing to shape a public image.",
                       artwork: "Madame X (Virginie Amélie Avegno Gautreau)",
                       observation: "Look at the silhouette and the angle of the head.",
                       artist: "John Singer Sargent", date: "1883–84",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/12127"),
        ExhibitionArea(id: "met-819", museumID: "met", name: "European Paintings 819", floor: "Floor 2",
                       introduction: "Gallery 819 in the European Paintings galleries.",
                       artwork: "Bridge over a Pond of Water Lilies",
                       observation: "Step back, then step close. When does the bridge turn into brushstrokes?",
                       artist: "Claude Monet", date: "1899",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/437127"),
        ExhibitionArea(id: "met-822", museumID: "met", name: "European Paintings 822", floor: "Floor 2",
                       introduction: "Gallery 822 in the European Paintings galleries.",
                       artwork: "Wheat Field with Cypresses",
                       observation: "Trace the swirls in the sky with your eyes. Where does the wind blow?",
                       artist: "Vincent van Gogh", date: "1889",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/436535")
    ]

    static func areas(for museumID: String) -> [ExhibitionArea] {
        var result: [ExhibitionArea] = []
        for area in areas {
            if area.museumID == museumID {
                result.append(area)
            }
        }
        return result
    }

    static func area(_ id: String) -> ExhibitionArea? {
        for area in areas {
            if area.id == id {
                return area
            }
        }
        return nil
    }

    // Name for a check-in: a gallery name or a museum name.
    static func placeName(_ id: String) -> String {
        if let area = area(id) {
            return area.name
        }
        if let room = FloorMapData.shared.room(id) {
            return room.name
        }
        for museum in museums {
            if museum.id == id {
                return museum.name
            }
        }
        return "Unknown place"
    }
}
