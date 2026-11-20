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

    // Gallery numbers follow the official Met map.
    // References: https://maps.metmuseum.org/ and the Met Collection API.
    static let areas = [
        ExhibitionArea(id: "met-131", museumID: "met", name: "The Temple of Dendur", floor: "Floor 1",
                       introduction: "Gallery 131 in the Egyptian Art galleries.",
                       artwork: "Sphinx of Hatshepsut",
                       observation: "Look at how the human face and lion’s body are joined.",
                       artist: "Ancient Egyptian", date: "ca. 1473–1458 BCE",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/544442"),
        ExhibitionArea(id: "met-371", museumID: "met", name: "European Armor", floor: "Floor 1",
                       introduction: "Gallery 371. Compare armor made for movement and armor made for protection.",
                       artwork: nil, observation: nil, artist: nil, date: nil, artworkSource: nil),
        ExhibitionArea(id: "met-700", museumID: "met", name: "Engelhard Court", floor: "Floor 1",
                       introduction: "Gallery 700 in the American Wing. Look at how the building frames the sculpture.",
                       artwork: nil, observation: nil, artist: nil, date: nil, artworkSource: nil),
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
                       artworkSource: "https://www.metmuseum.org/art/collection/search/12127")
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
