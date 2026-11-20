import Foundation
import Observation

// One manual check-in. placeID is a gallery id (like "met-131") or a museum id (like "moma").
struct CheckIn: Codable, Identifiable {
    let id: UUID
    let placeID: String
    let date: Date
}

struct PassportProgress: Codable {
    var checkIns: [CheckIn] = []
}

@Observable
class PassportStore {
    var progress = PassportProgress()
    var message = ""

    private let storageKey = "museumPassport.progress.v2"

    // Codable saves the progress as one JSON record on this device.
    // https://developer.apple.com/documentation/foundation/jsonencoder
    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey) {
            do {
                progress = try JSONDecoder().decode(PassportProgress.self, from: data)
            } catch {
                message = "Saved progress could not be opened."
            }
        }
    }

    func isCheckedIn(_ placeID: String) -> Bool {
        for checkIn in progress.checkIns {
            if checkIn.placeID == placeID {
                return true
            }
        }
        return false
    }

    func checkIn(_ placeID: String) {
        if isCheckedIn(placeID) {
            return
        }
        let checkIn = CheckIn(id: UUID(), placeID: placeID, date: Date())
        progress.checkIns.insert(checkIn, at: 0)
        save()
    }

    func undoCheckIn(_ placeID: String) {
        progress.checkIns.removeAll { $0.placeID == placeID }
        save()
    }

    // How many galleries of this museum are checked in.
    func galleryCount(for museumID: String) -> Int {
        var count = 0
        for area in MuseumData.areas {
            if area.museumID == museumID && isCheckedIn(area.id) {
                count += 1
            }
        }
        return count
    }

    // How many map galleries of this museum are checked in, on or off the route.
    func roomCount(for museumID: String) -> Int {
        var count = 0
        for checkIn in progress.checkIns {
            if let room = FloorMapData.shared.room(checkIn.placeID), room.museumID == museumID {
                count += 1
            }
        }
        return count
    }

    // A museum with galleries gets its stamp when every gallery is checked in.
    // A museum without galleries gets its stamp from one museum check-in.
    func hasStamp(_ museum: Museum) -> Bool {
        let total = MuseumData.areas(for: museum.id).count
        if total == 0 {
            return isCheckedIn(museum.id)
        }
        return galleryCount(for: museum.id) == total
    }

    var stampCount: Int {
        var count = 0
        for museum in MuseumData.museums {
            if hasStamp(museum) {
                count += 1
            }
        }
        return count
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(progress)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            message = "Your latest progress could not be saved."
        }
    }
}
