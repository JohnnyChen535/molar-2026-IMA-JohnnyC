import SwiftUI
import MapKit

struct MuseumView: View {
    let museum: Museum
    @Environment(PassportStore.self) private var passport
    @State private var floorID = ""
    @State private var selectedRoom: MapRoom?
    @State private var position = MapCameraPosition.camera(
        MapCamera(centerCoordinate: MetMapView.center, distance: 900, heading: MetMapView.heading, pitch: 0))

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

    // The five galleries with an introduction, used for the stamp.
    private var routeAreas: [ExhibitionArea] {
        MuseumData.areas(for: museum.id)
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
                           position: $position) { id in
                    selectedRoom = FloorMapData.shared.room(id)
                }
                .frame(maxHeight: .infinity)
            } else if let floor = currentFloor {
                FloorMapCanvas(floor: floor)
                    .frame(maxHeight: .infinity)
            } else {
                Text("The map could not be opened.")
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
                        ForEach(routeAreas) { area in
                            Button {
                                showOnMap(area.id)
                            } label: {
                                HStack {
                                    Image(systemName: passport.isCheckedIn(area.id) ? "checkmark.circle.fill" : "circle")
                                    Text(area.name)
                                    Spacer()
                                    Text(area.floor).foregroundStyle(.secondary)
                                }
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                    Section {
                        HStack {
                            Text("All galleries")
                            Spacer()
                            Text("\(passport.roomCount(for: museum.id)) / \(FloorMapData.shared.roomCount(for: museum.id))")
                                .foregroundStyle(.secondary)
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
            // The Met opens on Floor 1, where the first route galleries are.
            if floorID == "" {
                floorID = museum.id == "met" ? "met-1" : (floors.first?.id ?? "")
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

    // Switch to the gallery's floor, move the map to it, and open its details.
    private func showOnMap(_ id: String) {
        if let room = FloorMapData.shared.room(id) {
            floorID = room.floorID
            withAnimation {
                position = .camera(MapCamera(
                    centerCoordinate: CLLocationCoordinate2D(latitude: room.latitude, longitude: room.longitude),
                    distance: 200, heading: MetMapView.heading, pitch: 0))
            }
            selectedRoom = room
        }
    }
}

struct RoomView: View {
    let room: MapRoom
    @Environment(PassportStore.self) private var passport

    // Only the five route galleries have an introduction and artwork.
    private var area: ExhibitionArea? {
        MuseumData.area(room.id)
    }

    var body: some View {
        List {
            Section {
                if let area {
                    Text(area.introduction)
                } else {
                    Text("Gallery \(room.number), \(floorName).")
                }
                if passport.isCheckedIn(room.id) {
                    Label("Checked in", systemImage: "checkmark.circle.fill")
                } else {
                    Button("Check in here") { passport.checkIn(room.id) }
                }
            }

            if let area, let artwork = area.artwork {
                Section("Artwork") {
                    Text(artwork).font(.headline)
                    if let artist = area.artist, let date = area.date {
                        Text("\(artist), \(date)").foregroundStyle(.secondary)
                    }
                    if let observation = area.observation {
                        Text(observation)
                    }
                    if let source = area.artworkSource, let url = URL(string: source) {
                        Link("Collection record", destination: url)
                    }
                }
            }

            if passport.isCheckedIn(room.id) {
                Section {
                    Button("Undo check-in", role: .destructive) { passport.undoCheckIn(room.id) }
                }
            }
        }
        .navigationTitle(area?.name ?? room.name)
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
