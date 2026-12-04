// The Met's floors drawn on the real city map with MapKit.
// MKMapView is used through UIViewRepresentable, because the floor's shapes
// can be removed and added directly while the camera stays where it is.
// https://developer.apple.com/documentation/mapkit/mkmapview
// https://developer.apple.com/documentation/mapkit/mkpolygonrenderer
// https://developer.apple.com/documentation/mapkit/displaying-an-indoor-map
import SwiftUI
import MapKit

// A gallery number shown on the map.
class RoomLabel: NSObject, MKAnnotation {
    let room: MapRoom
    let coordinate: CLLocationCoordinate2D

    init(room: MapRoom) {
        self.room = room
        coordinate = CLLocationCoordinate2D(latitude: room.latitude, longitude: room.longitude)
    }
}

// An icon for a restroom, a place to eat, a shop, a coat check, or tickets.
class FacilityPin: NSObject, MKAnnotation {
    let shape: MapShape
    let coordinate: CLLocationCoordinate2D

    init(shape: MapShape) {
        self.shape = shape
        coordinate = CLLocationCoordinate2D(latitude: shape.latitude, longitude: shape.longitude)
    }
}

struct MetMapView: UIViewRepresentable {
    let floorID: String
    let routeIDs: [String]
    let checkedIn: [String]
    let selectedID: String?
    // The gallery to move the camera to. It moves each time focusCount goes up.
    let focusRoom: MapRoom?
    let focusCount: Int
    let onSelect: (String) -> Void

    // The Met's long side runs along Fifth Avenue.
    // Turning the map by 299 degrees makes Fifth Avenue go left to right.
    static let heading: Double = 299
    static let center = CLLocationCoordinate2D(latitude: 40.7794, longitude: -73.9634)

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        let style = MKStandardMapConfiguration(elevationStyle: .flat, emphasisStyle: .muted)
        style.pointOfInterestFilter = .excludingAll
        map.preferredConfiguration = style
        map.isPitchEnabled = false
        map.camera = MKMapCamera(lookingAtCenter: Self.center, fromDistance: 900, pitch: 0, heading: Self.heading)
        // Stay near the Met, between one room and the whole park.
        map.cameraBoundary = MKMapView.CameraBoundary(coordinateRegion: MKCoordinateRegion(
            center: Self.center, latitudinalMeters: 1500, longitudinalMeters: 1500))
        map.cameraZoomRange = MKMapView.CameraZoomRange(minCenterCoordinateDistance: 120,
                                                        maxCenterCoordinateDistance: 3000)
        map.addGestureRecognizer(UITapGestureRecognizer(
            target: context.coordinator, action: #selector(Coordinator.tapped(_:))))
        return map
    }

    // SwiftUI calls this when the floor, check-ins, or selection change.
    func updateUIView(_ map: MKMapView, context: Context) {
        let coordinator = context.coordinator
        coordinator.parent = self

        if coordinator.floorID != floorID {
            coordinator.floorID = floorID
            coordinator.checkedIn = checkedIn
            coordinator.selectedID = selectedID
            coordinator.showFloor(on: map)
        } else if coordinator.checkedIn != checkedIn || coordinator.selectedID != selectedID {
            coordinator.checkedIn = checkedIn
            coordinator.selectedID = selectedID
            coordinator.drawRooms(on: map)
            coordinator.showLabels(on: map, always: true)
        }

        if coordinator.focusCount != focusCount {
            coordinator.focusCount = focusCount
            if let room = focusRoom {
                let camera = MKMapCamera(
                    lookingAtCenter: CLLocationCoordinate2D(latitude: room.latitude, longitude: room.longitude),
                    fromDistance: 200, pitch: 0, heading: Self.heading)
                map.setCamera(camera, animated: true)
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: MetMapView
        var floorID = ""
        var checkedIn: [String] = []
        var selectedID: String?
        var focusCount = 0
        // The galleries of the current floor, and their shapes in the same order.
        var rooms: [MapRoom] = []
        var roomShapes: [MKPolygon] = []
        // The galleries whose numbers are on the map now.
        var labeledIDs: [String] = []

        init(_ parent: MetMapView) { self.parent = parent }

        // Replace everything on the map with the shapes of the current floor.
        // The camera is not touched, so the map stays where it is.
        func showFloor(on map: MKMapView) {
            map.removeOverlays(map.overlays)
            map.removeAnnotations(map.annotations)
            roomShapes = []
            labeledIDs = []

            // Floor, corridors, staff areas, and facilities.
            for shape in FloorMapData.shared.shapes(on: floorID) {
                let polygon = MetMapView.polygon(shape.rings)
                // The title tells the renderer below how to color this shape.
                polygon.title = "background " + shape.kind
                map.addOverlay(polygon)
                if shape.icon != "" {
                    map.addAnnotation(FacilityPin(shape: shape))
                }
            }

            rooms = FloorMapData.shared.rooms(on: floorID)
            drawRooms(on: map)
            showLabels(on: map, always: true)
        }

        // Draw the galleries again, so their colors match the check-ins and selection.
        func drawRooms(on map: MKMapView) {
            map.removeOverlays(roomShapes)
            roomShapes = []
            for room in rooms {
                let polygon = MetMapView.polygon(room.rings)
                polygon.title = room.id
                roomShapes.append(polygon)
            }
            map.addOverlays(roomShapes)
        }

        // A gallery number shows when its room is big enough on screen,
        // so big rooms get numbers first and small rooms do not overlap.
        func showLabels(on map: MKMapView, always: Bool) {
            let distance = map.camera.centerCoordinateDistance
            var ids: [String] = []
            var newLabels: [RoomLabel] = []
            for room in rooms {
                if room.size / distance > 0.028 {
                    ids.append(room.id)
                    newLabels.append(RoomLabel(room: room))
                }
            }
            // Zooming a little usually shows the same numbers. Then nothing has to change.
            if ids == labeledIDs && !always {
                return
            }
            labeledIDs = ids
            var oldLabels: [MKAnnotation] = []
            for annotation in map.annotations {
                if annotation is RoomLabel {
                    oldLabels.append(annotation)
                }
            }
            map.removeAnnotations(oldLabels)
            map.addAnnotations(newLabels)
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            showLabels(on: mapView, always: false)
        }

        // Colors for each shape.
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            guard let polygon = overlay as? MKPolygon else {
                return MKOverlayRenderer(overlay: overlay)
            }
            let renderer = MKPolygonRenderer(polygon: polygon)
            let title = polygon.title ?? ""

            if title.hasPrefix("background") {
                var gray: CGFloat = 0.9
                if title == "background floor" { gray = 0.95 }
                if title == "background corridor" { gray = 0.98 }
                if title == "background staff" { gray = 0.86 }
                renderer.fillColor = UIColor(white: gray, alpha: 1)
                renderer.strokeColor = UIColor(white: 0.7, alpha: 1)
                renderer.lineWidth = 0.5
                return renderer
            }

            // Galleries: white, gray on the route, black after check-in.
            if checkedIn.contains(title) {
                renderer.fillColor = UIColor(white: 0.15, alpha: 1)
            } else if parent.routeIDs.contains(title) {
                renderer.fillColor = UIColor(white: 0.78, alpha: 1)
            } else {
                renderer.fillColor = .white
            }
            renderer.strokeColor = .black
            if title == selectedID {
                renderer.lineWidth = 3
            } else if parent.routeIDs.contains(title) {
                renderer.lineWidth = 1.5
            } else {
                renderer.lineWidth = 0.5
            }
            return renderer
        }

        // Views for gallery numbers and facility icons.
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let label = annotation as? RoomLabel {
                let view = MKAnnotationView(annotation: annotation, reuseIdentifier: nil)
                let text = UILabel()
                text.text = label.room.number
                text.font = .systemFont(ofSize: 11)
                text.textColor = checkedIn.contains(label.room.id) ? .white : .black
                text.sizeToFit()
                view.bounds = text.bounds
                view.addSubview(text)
                // Taps go through to the map, so the gallery under the number opens.
                view.isEnabled = false
                view.isUserInteractionEnabled = false
                return view
            }
            if let pin = annotation as? FacilityPin {
                let view = MKAnnotationView(annotation: annotation, reuseIdentifier: nil)
                let symbol = UIImage(systemName: pin.shape.icon,
                                     withConfiguration: UIImage.SymbolConfiguration(pointSize: 11))
                let icon = UIImageView(image: symbol)
                icon.tintColor = .white
                icon.contentMode = .center
                icon.backgroundColor = .black
                icon.frame = CGRect(x: 0, y: 0, width: 22, height: 22)
                icon.layer.cornerRadius = 11
                view.bounds = icon.bounds
                view.addSubview(icon)
                view.isEnabled = false
                view.isUserInteractionEnabled = false
                view.accessibilityLabel = pin.shape.name
                return view
            }
            return nil
        }

        // Turn the tapped screen point into a coordinate, then find its gallery.
        @objc func tapped(_ gesture: UITapGestureRecognizer) {
            guard let map = gesture.view as? MKMapView else { return }
            let coordinate = map.convert(gesture.location(in: map), toCoordinateFrom: map)
            for room in rooms {
                if MetMapView.contains(coordinate, rings: room.rings) {
                    parent.onSelect(room.id)
                    return
                }
            }
        }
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
