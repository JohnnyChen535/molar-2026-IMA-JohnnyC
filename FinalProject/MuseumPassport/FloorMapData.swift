import Foundation

struct MuseumFloor: Codable, Identifiable {
    let id: String
    let museumID: String
    let name: String
    // Empty for The Met, which is drawn from shapes instead of a picture.
    let image: String
    let width: Double
    let height: Double
    let source: String
    let credit: String
    let version: String

    // "Floor 1M" becomes "1M" so all floors fit in one picker.
    var shortName: String {
        name.replacingOccurrences(of: "Floor ", with: "")
    }
}

// A gallery that can be tapped and checked in.
struct MapRoom: Codable, Identifiable, Hashable {
    let id: String
    let museumID: String
    let floorID: String
    let number: String
    let name: String
    // Label position and shorter side in meters. Only used on the Met's MapKit map.
    let latitude: Double
    let longitude: Double
    let size: Double
    // The first ring is the outline, the others are holes.
    // The Met: each point is [latitude, longitude].
    // MoMA: each point is [x, y] as a fraction of the floor picture.
    let rings: [[[Double]]]
}

// Background parts of a floor: the floor itself, corridors, staff areas, and facilities.
struct MapShape: Codable {
    let floorID: String
    let kind: String
    // The source category, like toilet, cafe, or shop.
    let type: String
    let name: String
    let latitude: Double
    let longitude: Double
    let rings: [[[Double]]]

    // SF Symbol for visitor facilities. Empty means no icon.
    var icon: String {
        if type == "toilet" { return "toilet" }
        if type == "restaurant" { return "fork.knife" }
        if type == "cafe" { return "cup.and.saucer" }
        if type == "bar" { return "wineglass" }
        if type == "shop" { return "bag" }
        if type == "cloakroom" { return "hanger" }
        if type == "tickets" { return "ticket" }
        return ""
    }
}

struct FloorMapData: Codable {
    let floors: [MuseumFloor]
    let rooms: [MapRoom]
    let shapes: [MapShape]

    func floors(for museumID: String) -> [MuseumFloor] {
        var result: [MuseumFloor] = []
        for floor in floors {
            if floor.museumID == museumID {
                result.append(floor)
            }
        }
        return result
    }

    func rooms(on floorID: String) -> [MapRoom] {
        var result: [MapRoom] = []
        for room in rooms {
            if room.floorID == floorID {
                result.append(room)
            }
        }
        return result
    }

    func shapes(on floorID: String) -> [MapShape] {
        var result: [MapShape] = []
        for shape in shapes {
            if shape.floorID == floorID {
                result.append(shape)
            }
        }
        return result
    }

    func room(_ id: String) -> MapRoom? {
        for room in rooms {
            if room.id == id {
                return room
            }
        }
        return nil
    }

    func roomCount(for museumID: String) -> Int {
        var count = 0
        for room in rooms {
            if room.museumID == museumID {
                count += 1
            }
        }
        return count
    }

    static let shared: FloorMapData = {
        guard let url = Bundle.main.url(forResource: "MuseumMaps", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let maps = try? JSONDecoder().decode(FloorMapData.self, from: data) else {
            return FloorMapData(floors: [], rooms: [], shapes: [])
        }
        return maps
    }()
}
