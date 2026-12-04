import Foundation

// One achievement with its progress. It is earned when progress reaches the goal.
struct Achievement: Identifiable {
    let id: String
    // The group it belongs to, like "Museum Visit" or "Artwork Discovery".
    let kind: String
    let title: String
    let progress: Int
    let goal: Int

    var earned: Bool {
        progress >= goal
    }
}

// Achievements and records are worked out from the saved check-ins,
// so nothing extra has to be stored. An extension adds these to PassportStore
// while keeping them in their own file.
extension PassportStore {

    // The museum a check-in belongs to: the gallery's museum, or the place itself.
    func museumID(for placeID: String) -> String {
        if let room = FloorMapData.shared.room(placeID) {
            return room.museumID
        }
        return placeID
    }

    // True after any check-in at this museum, in a gallery or at the entrance.
    func hasVisited(_ museumID: String) -> Bool {
        for checkIn in progress.checkIns {
            if self.museumID(for: checkIn.placeID) == museumID {
                return true
            }
        }
        return false
    }

    var visitedMuseumCount: Int {
        var count = 0
        for museum in MuseumData.museums {
            if hasVisited(museum.id) {
                count += 1
            }
        }
        return count
    }

    // Every route gallery has one artwork card.
    var artworkCount: Int {
        var count = 0
        for area in MuseumData.areas {
            if isCheckedIn(area.id) {
                count += 1
            }
        }
        return count
    }

    // All checked-in galleries, on or off a route.
    var galleryTotal: Int {
        var count = 0
        for checkIn in progress.checkIns {
            if FloorMapData.shared.room(checkIn.placeID) != nil {
                count += 1
            }
        }
        return count
    }

    // Minutes spent at a museum. For each day, it is the time from the first
    // check-in to the last check-in there. One check-in alone counts as 0 minutes.
    func minutes(at museumID: String) -> Int {
        var firstOfDay: [Date: Date] = [:]
        var lastOfDay: [Date: Date] = [:]
        for checkIn in progress.checkIns {
            if self.museumID(for: checkIn.placeID) != museumID {
                continue
            }
            let day = Calendar.current.startOfDay(for: checkIn.date)
            if let first = firstOfDay[day] {
                if checkIn.date < first {
                    firstOfDay[day] = checkIn.date
                }
            } else {
                firstOfDay[day] = checkIn.date
            }
            if let last = lastOfDay[day] {
                if checkIn.date > last {
                    lastOfDay[day] = checkIn.date
                }
            } else {
                lastOfDay[day] = checkIn.date
            }
        }
        var seconds = 0.0
        for day in firstOfDay.keys {
            if let first = firstOfDay[day], let last = lastOfDay[day] {
                seconds += last.timeIntervalSince(first)
            }
        }
        return Int(seconds / 60)
    }

    var totalMinutes: Int {
        var total = 0
        for museum in MuseumData.museums {
            total += minutes(at: museum.id)
        }
        return total
    }

    // The five kinds of achievements from the project proposal.
    // Limited exhibitions are not included yet.
    var achievements: [Achievement] {
        var list: [Achievement] = []

        // Museum Visit: check in at a museum.
        for museum in MuseumData.museums {
            list.append(Achievement(id: "visit-" + museum.id, kind: "Museum Visit",
                                    title: museum.name,
                                    progress: hasVisited(museum.id) ? 1 : 0, goal: 1))
        }

        // Exhibition Stamp: visit exhibition areas.
        list.append(Achievement(id: "stamp-1", kind: "Exhibition Stamp", title: "First gallery",
                                progress: galleryTotal, goal: 1))
        list.append(Achievement(id: "stamp-10", kind: "Exhibition Stamp", title: "10 galleries",
                                progress: galleryTotal, goal: 10))
        list.append(Achievement(id: "stamp-50", kind: "Exhibition Stamp", title: "50 galleries",
                                progress: galleryTotal, goal: 50))
        list.append(Achievement(id: "stamp-100", kind: "Exhibition Stamp", title: "100 galleries",
                                progress: galleryTotal, goal: 100))

        // Museum Explorer: complete a museum's route.
        for museum in MuseumData.museums {
            let total = MuseumData.areas(for: museum.id).count
            if total > 0 {
                list.append(Achievement(id: "explorer-" + museum.id, kind: "Museum Explorer",
                                        title: museum.name,
                                        progress: galleryCount(for: museum.id), goal: total))
            }
        }

        // City Explorer: visit every museum in the city.
        list.append(Achievement(id: "city-nyc", kind: "City Explorer", title: "New York",
                                progress: visitedMuseumCount, goal: MuseumData.museums.count))

        // Artwork Discovery: collect artwork cards.
        list.append(Achievement(id: "art-1", kind: "Artwork Discovery", title: "First artwork",
                                progress: artworkCount, goal: 1))
        list.append(Achievement(id: "art-12", kind: "Artwork Discovery", title: "12 artworks",
                                progress: artworkCount, goal: 12))
        list.append(Achievement(id: "art-all", kind: "Artwork Discovery", title: "Every artwork",
                                progress: artworkCount, goal: MuseumData.areas.count))
        return list
    }

    var earnedAchievementCount: Int {
        var count = 0
        for achievement in achievements {
            if achievement.earned {
                count += 1
            }
        }
        return count
    }
}

// "95" becomes "1 h 35 min".
func timeText(_ minutes: Int) -> String {
    if minutes < 60 {
        return "\(minutes) min"
    }
    return "\(minutes / 60) h \(minutes % 60) min"
}
