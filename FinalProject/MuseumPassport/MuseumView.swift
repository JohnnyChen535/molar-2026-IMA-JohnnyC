import SwiftUI

struct MuseumView: View {
    let museum: Museum
    @Environment(PassportStore.self) private var passport
    @State private var floorID = ""
    @State private var selectedRoom: MapRoom?
    // The gallery the Met map should move to. Raising focusCount starts the move.
    @State private var focusRoom: MapRoom?
    @State private var focusCount = 0

    private var floors: [MuseumFloor] {
        FloorMapData.shared.floors(for: museum.id)
    }

    private var currentFloor: MuseumFloor? {
        for floor in floors {
            if floor.id == floorID {
                return floor
            }
        }
        return floors.first
    }

    // The route galleries with an introduction, used for the stamp.
    private var routeAreas: [ExhibitionArea] {
        MuseumData.areas(for: museum.id)
    }

    // The route galleries on the floor that is showing.
    private var floorAreas: [ExhibitionArea] {
        var result: [ExhibitionArea] = []
        for area in routeAreas {
            if let room = FloorMapData.shared.room(area.id), room.floorID == floorID {
                result.append(area)
            }
        }
        return result
    }

    private var routeIDs: [String] {
        var ids: [String] = []
        for area in routeAreas {
            ids.append(area.id)
        }
        return ids
    }

    var body: some View {
        VStack(spacing: 0) {
            if floors.count > 1 {
                Picker("Floor", selection: $floorID) {
                    ForEach(floors) { floor in
                        Text(floor.shortName).tag(floor.id)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
            }

            if museum.id == "met" {
                MetMapView(floorID: floorID,
                           routeIDs: routeIDs,
                           checkedIn: checkedInIDs,
                           selectedID: selectedRoom?.id,
                           focusRoom: focusRoom,
                           focusCount: focusCount) { id in
                    selectedRoom = FloorMapData.shared.room(id)
                }
                .frame(maxHeight: .infinity)
            } else if let floor = currentFloor {
                FloorMapCanvas(floor: floor,
                               rooms: FloorMapData.shared.rooms(on: floor.id),
                               routeIDs: routeIDs,
                               checkedIn: checkedInIDs,
                               selectedID: selectedRoom?.id) { id in
                    selectedRoom = FloorMapData.shared.room(id)
                }
                .frame(maxHeight: .infinity)
            } else {
                Text(floors.isEmpty ? "No indoor map for this place." : "The map could not be opened.")
                    .frame(maxHeight: .infinity)
            }

            List {
                if routeAreas.isEmpty {
                    Section {
                        if passport.isCheckedIn(museum.id) {
                            Label("Checked in", systemImage: "checkmark.seal.fill")
                            Button("Undo check-in") { passport.undoCheckIn(museum.id) }
                        } else {
                            Button("Check in at \(museum.name)") { passport.checkIn(museum.id) }
                        }
                    }
                } else {
                    Section("Route \(passport.galleryCount(for: museum.id)) / \(routeAreas.count)") {
                        // The list follows the floor picker.
                        if floorAreas.isEmpty {
                            Text("No route galleries on this floor.").foregroundStyle(.secondary)
                        }
                        ForEach(floorAreas) { area in
                            Button {
                                showOnMap(area.id)
                            } label: {
                                HStack {
                                    Text(area.name)
                                    Spacer()
                                    if passport.isCheckedIn(area.id) {
                                        Image(systemName: "checkmark")
                                            .accessibilityLabel("Checked in")
                                    }
                                    Text(area.number).foregroundStyle(.secondary)
                                    // The arrow shows that the row opens the gallery.
                                    Image(systemName: "chevron.right")
                                        .font(.footnote)
                                        .foregroundStyle(.tertiary)
                                        .accessibilityHidden(true)
                                }
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                    // Only shown when the map has more galleries than the route.
                    if FloorMapData.shared.roomCount(for: museum.id) > routeAreas.count {
                        Section {
                            HStack {
                                Text("All galleries")
                                Spacer()
                                Text("\(passport.roomCount(for: museum.id)) / \(FloorMapData.shared.roomCount(for: museum.id))")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                if let url = URL(string: museum.guideURL) {
                    Link("Official museum map", destination: url)
                }
            }
            .frame(height: 280)
        }
        .navigationTitle(museum.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Open on the floor of the first route gallery, or the first floor.
            if floorID == "" {
                floorID = floors.first?.id ?? ""
                if let first = routeAreas.first, let room = FloorMapData.shared.room(first.id) {
                    floorID = room.floorID
                }
            }
        }
        .sheet(item: $selectedRoom) { room in
            NavigationStack {
                RoomView(room: room)
                    .toolbar {
                        Button("Done") { selectedRoom = nil }
                    }
            }
            .presentationDetents([.medium, .large])
        }
    }

    private var checkedInIDs: [String] {
        var ids: [String] = []
        for checkIn in passport.progress.checkIns {
            ids.append(checkIn.placeID)
        }
        return ids
    }

    // Move the map to the gallery and open its details.
    private func showOnMap(_ id: String) {
        if let room = FloorMapData.shared.room(id) {
            // Only the Met map has a camera to move.
            if museum.id == "met" {
                focusRoom = room
                focusCount += 1
            }
            selectedRoom = room
        }
    }
}

struct RoomView: View {
    let room: MapRoom
    @Environment(PassportStore.self) private var passport

    // Only the route galleries have an introduction and artwork.
    private var area: ExhibitionArea? {
        MuseumData.area(room.id)
    }

    var body: some View {
        List {
            Section {
                // The Met's galleries have an official name as well as a number.
                if room.number != "" && room.name != "Gallery \(room.number)" {
                    Text(room.name).font(.headline)
                }
                if let area {
                    Text(area.introduction)
                } else {
                    Text(floorName)
                }
                if passport.isCheckedIn(room.id) {
                    Label("Checked in", systemImage: "checkmark.circle.fill")
                } else {
                    Button("Check in here") { passport.checkIn(room.id) }
                }
            }

            if let area {
                ArtworkSection(area: area)
            }

            if passport.isCheckedIn(room.id) {
                Section {
                    Button("Undo check-in", role: .destructive) { passport.undoCheckIn(room.id) }
                }
            }
        }
        .navigationTitle(room.number == "" ? room.name : "Gallery \(room.number)")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var floorName: String {
        for floor in FloorMapData.shared.floors {
            if floor.id == room.floorID {
                return floor.name
            }
        }
        return ""
    }
}
