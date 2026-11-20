// The Met's floors drawn on the real city map with MapKit.
// https://developer.apple.com/documentation/mapkit/mappolygon
// https://developer.apple.com/documentation/mapkit/mapreader
import SwiftUI
import MapKit

struct MetMapView: View {
    let floorID: String
    let routeIDs: [String]
    let checkedIn: [String]
    let selectedID: String?
    @Binding var position: MapCameraPosition
    let onSelect: (String) -> Void
    // How far away the camera is, in meters. Labels show when it is close.
    @State private var distance: Double = 900

    // The Met's long side runs along Fifth Avenue.
    // Turning the map by 299 degrees makes Fifth Avenue go left to right.
    static let heading: Double = 299
    static let center = CLLocationCoordinate2D(latitude: 40.7794, longitude: -73.9634)
    // Stay near the Met, between one room and the whole park.
    static let bounds = MapCameraBounds(
        centerCoordinateBounds: MKCoordinateRegion(center: center, latitudinalMeters: 1500, longitudinalMeters: 1500),
        minimumDistance: 120, maximumDistance: 3000)

    private var rooms: [MapRoom] {
        FloorMapData.shared.rooms(on: floorID)
    }

    private var shapes: [MapShape] {
        FloorMapData.shared.shapes(on: floorID)
    }

    var body: some View {
        MapReader { proxy in
            Map(position: $position, bounds: Self.bounds) {
                // Floor, corridors, staff areas, and facilities.
                ForEach(0..<shapes.count, id: \.self) { index in
                    MapPolygon(Self.polygon(shapes[index].rings))
                        .foregroundStyle(Color(white: gray(for: shapes[index].kind)))
                        .stroke(Color(white: 0.7), lineWidth: 0.5)
                }
                // Galleries: white, gray on the route, black after check-in.
                ForEach(rooms) { room in
                    MapPolygon(Self.polygon(room.rings))
                        .foregroundStyle(fill(for: room))
                        .stroke(.black, lineWidth: lineWidth(for: room))
                }
                if distance < 300 {
                    ForEach(rooms) { room in
                        Annotation("", coordinate: CLLocationCoordinate2D(latitude: room.latitude, longitude: room.longitude)) {
                            Text(room.number)
                                .font(.caption2)
                                .foregroundStyle(checkedIn.contains(room.id) ? .white : .black)
                                .allowsHitTesting(false)
                        }
                    }
                }
            }
            .mapStyle(.standard(emphasis: .muted, pointsOfInterest: .excludingAll))
            .onMapCameraChange { context in
                distance = context.camera.distance
            }
            .onTapGesture { point in
                // Turn the tapped screen point into a coordinate, then find its gallery.
                if let coordinate = proxy.convert(point, from: .local) {
                    for room in rooms {
                        if Self.contains(coordinate, rings: room.rings) {
                            onSelect(room.id)
                            return
                        }
                    }
                }
            }
        }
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
