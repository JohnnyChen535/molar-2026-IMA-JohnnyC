// The Met's floors drawn on the real city map with MapKit.
// https://developer.apple.com/documentation/mapkit/mappolygon
// https://developer.apple.com/documentation/mapkit/mapreader
import SwiftUI
import MapKit

// A gallery with its map polygon already built.
struct RoomShape: Identifiable {
    let id: String
    let room: MapRoom
    let polygon: MKPolygon
}

// A background shape or facility with its map polygon already built.
// The id includes the floor, so MapKit redraws when the floor changes.
struct BackgroundShape: Identifiable {
    let id: String
    let shape: MapShape
    let polygon: MKPolygon
}

struct MetMapView: View {
    let floorID: String
    let routeIDs: [String]
    let checkedIn: [String]
    let selectedID: String?
    @Binding var position: MapCameraPosition
    let onSelect: (String) -> Void
    // How far away the camera is, in meters. More labels show when it is close.
    @State private var distance: Double = 560

    // The Met's long side runs along Fifth Avenue.
    // Turning the map by 299 degrees makes Fifth Avenue go left to right.
    static let heading: Double = 299
    static let center = CLLocationCoordinate2D(latitude: 40.7794, longitude: -73.9634)
    // Stay near the Met, between one room and the whole park.
    static let bounds = MapCameraBounds(
        centerCoordinateBounds: MKCoordinateRegion(center: center, latitudinalMeters: 1500, longitudinalMeters: 1500),
        minimumDistance: 120, maximumDistance: 3000)

    // The shapes of the current floor. They are built once per floor in loadFloor,
    // because building hundreds of polygons on every redraw is slow.
    @State private var rooms: [RoomShape] = []
    @State private var background: [BackgroundShape] = []
    @State private var facilities: [BackgroundShape] = []

    var body: some View {
        MapReader { proxy in
            Map(position: $position, bounds: Self.bounds) {
                // Floor, corridors, staff areas, and facilities.
                ForEach(background) { item in
                    MapPolygon(item.polygon)
                        .foregroundStyle(Color(white: gray(for: item.shape.kind)))
                        .stroke(Color(white: 0.7), lineWidth: 0.5)
                }
                // Galleries: white, gray on the route, black after check-in.
                ForEach(rooms) { item in
                    MapPolygon(item.polygon)
                        .foregroundStyle(fill(for: item.room))
                        .stroke(.black, lineWidth: lineWidth(for: item.room))
                }
                // A gallery number shows when its room is big enough on screen,
                // so big rooms get numbers first and small rooms do not overlap.
                ForEach(rooms) { item in
                    if item.room.size / distance > 0.025 {
                        Annotation("", coordinate: CLLocationCoordinate2D(latitude: item.room.latitude, longitude: item.room.longitude)) {
                            Text(item.room.number)
                                .font(.caption2)
                                .foregroundStyle(checkedIn.contains(item.id) ? .white : .black)
                                .allowsHitTesting(false)
                        }
                    }
                }
                // Icons for restrooms, places to eat, shops, and coat checks.
                ForEach(facilities) { item in
                    Annotation("", coordinate: CLLocationCoordinate2D(latitude: item.shape.latitude,
                                                                      longitude: item.shape.longitude)) {
                        Image(systemName: item.shape.icon)
                            .font(.caption2)
                            .foregroundStyle(.white)
                            .padding(4)
                            .background(.black, in: Circle())
                            .allowsHitTesting(false)
                            .accessibilityLabel(item.shape.name)
                    }
                }
            }
            .mapStyle(.standard(emphasis: .muted, pointsOfInterest: .excludingAll))
            // A new id makes the map draw again from scratch when the floor changes.
            // Without it, the old floor's shapes stayed on screen.
            .id(floorID)
            .onMapCameraChange { context in
                distance = context.camera.distance
            }
            .onTapGesture { point in
                // Turn the tapped screen point into a coordinate, then find its gallery.
                if let coordinate = proxy.convert(point, from: .local) {
                    for item in rooms {
                        if Self.contains(coordinate, rings: item.room.rings) {
                            onSelect(item.id)
                            return
                        }
                    }
                }
            }
        }
        .onAppear { loadFloor() }
        .onChange(of: floorID) { loadFloor() }
    }

    private func loadFloor() {
        var newRooms: [RoomShape] = []
        for room in FloorMapData.shared.rooms(on: floorID) {
            newRooms.append(RoomShape(id: room.id, room: room, polygon: Self.polygon(room.rings)))
        }
        rooms = newRooms

        var newBackground: [BackgroundShape] = []
        var newFacilities: [BackgroundShape] = []
        var number = 0
        for shape in FloorMapData.shared.shapes(on: floorID) {
            number += 1
            let item = BackgroundShape(id: "\(floorID)-\(number)", shape: shape, polygon: Self.polygon(shape.rings))
            newBackground.append(item)
            if shape.icon != "" {
                newFacilities.append(item)
            }
        }
        background = newBackground
        facilities = newFacilities
    }

    private func gray(for kind: String) -> Double {
        if kind == "floor" { return 0.95 }
        if kind == "corridor" { return 0.98 }
        if kind == "staff" { return 0.86 }
        return 0.9
    }

    private func fill(for room: MapRoom) -> Color {
        if checkedIn.contains(room.id) {
            return Color(white: 0.15)
        }
        if routeIDs.contains(room.id) {
            return Color(white: 0.78)
        }
        return .white
    }

    private func lineWidth(for room: MapRoom) -> CGFloat {
        if room.id == selectedID {
            return 3
        }
        if routeIDs.contains(room.id) {
            return 1.5
        }
        return 0.5
    }

    static func coordinates(_ ring: [[Double]]) -> [CLLocationCoordinate2D] {
        var result: [CLLocationCoordinate2D] = []
        for point in ring {
            result.append(CLLocationCoordinate2D(latitude: point[0], longitude: point[1]))
        }
        return result
    }

    // The first ring is the outline, the others are holes.
    static func polygon(_ rings: [[[Double]]]) -> MKPolygon {
        var holes: [MKPolygon] = []
        for ring in rings.dropFirst() {
            let points = coordinates(ring)
            holes.append(MKPolygon(coordinates: points, count: points.count))
        }
        let outline = coordinates(rings[0])
        return MKPolygon(coordinates: outline, count: outline.count, interiorPolygons: holes)
    }

    // Ray casting: draw a line from the point and count how many edges it crosses.
    // An odd number means the point is inside. Holes cancel out automatically.
    static func contains(_ point: CLLocationCoordinate2D, rings: [[[Double]]]) -> Bool {
        var inside = false
        for ring in rings {
            var previous = ring.count - 1
            for current in 0..<ring.count {
                let a = ring[current]
                let b = ring[previous]
                if (a[0] > point.latitude) != (b[0] > point.latitude) {
                    let crossing = (b[1] - a[1]) * (point.latitude - a[0]) / (b[0] - a[0]) + a[1]
                    if point.longitude < crossing {
                        inside = !inside
                    }
                }
                previous = current
            }
        }
        return inside
    }
}
