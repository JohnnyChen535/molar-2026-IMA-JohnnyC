import SwiftUI
import UIKit

// Shows a museum's own map picture (MoMA, the Guggenheim, and Natural History) with pinch to zoom.
// Galleries drawn on top of the picture can be tapped.
// UIScrollView handles the zooming, and CAShapeLayer draws the gallery shapes.
// https://developer.apple.com/documentation/uikit/uiscrollview
// https://developer.apple.com/documentation/quartzcore/cashapelayer
struct FloorMapCanvas: UIViewRepresentable {
    let floor: MuseumFloor
    let rooms: [MapRoom]
    let routeIDs: [String]
    let checkedIn: [String]
    let selectedID: String?
    let onSelect: (String) -> Void

    func makeUIView(context: Context) -> MuseumMapScrollView {
        let view = MuseumMapScrollView()
        view.delegate = context.coordinator
        view.mapImage.addGestureRecognizer(UITapGestureRecognizer(
            target: context.coordinator, action: #selector(Coordinator.selectRoom(_:))))
        return view
    }

    func updateUIView(_ view: MuseumMapScrollView, context: Context) {
        context.coordinator.parent = self
        view.show(floor: floor)
        view.drawRooms(rooms, routeIDs: routeIDs, checkedIn: checkedIn, selectedID: selectedID)
        view.mapImage.accessibilityLabel = "Museum map, \(floor.name). Pinch to zoom."
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIScrollViewDelegate {
        var parent: FloorMapCanvas
        init(_ parent: FloorMapCanvas) { self.parent = parent }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            (scrollView as? MuseumMapScrollView)?.mapImage
        }

        // Find the gallery under the tapped point.
        @objc func selectRoom(_ gesture: UITapGestureRecognizer) {
            guard let map = gesture.view else { return }
            let point = gesture.location(in: map)
            for room in parent.rooms {
                if MuseumMapScrollView.path(room.rings, size: map.bounds.size).contains(point) {
                    parent.onSelect(room.id)
                    return
                }
            }
        }
    }
}

class MuseumMapScrollView: UIScrollView {
    let mapImage = UIImageView()
    private var floorID = ""
    private var previousSize = CGSize.zero
    private var needsFit = true
    private var rooms: [MapRoom] = []
    private let roomLayer = CALayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        mapImage.isUserInteractionEnabled = true
        mapImage.isAccessibilityElement = true
        addSubview(mapImage)
        mapImage.layer.addSublayer(roomLayer)
        bouncesZoom = true
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
    }

    required init?(coder: NSCoder) { fatalError("Use init(frame:)") }

    func show(floor: MuseumFloor) {
        guard floorID != floor.id else { return }
        floorID = floor.id
        setZoomScale(1, animated: false)
        mapImage.image = nil
        if let url = Bundle.main.url(forResource: floor.image, withExtension: "png") {
            mapImage.image = UIImage(contentsOfFile: url.path)
        }
        mapImage.bounds = CGRect(x: 0, y: 0, width: floor.width, height: floor.height)
        mapImage.frame = mapImage.bounds
        contentSize = mapImage.bounds.size
        needsFit = true
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.height > 0, mapImage.bounds.width > 0 else { return }
        if needsFit || previousSize != bounds.size {
            // Start with the whole floor on screen.
            let fit = min(bounds.width / mapImage.bounds.width, bounds.height / mapImage.bounds.height)
            minimumZoomScale = fit
            maximumZoomScale = fit * 5
            setZoomScale(fit, animated: false)
            previousSize = bounds.size
            needsFit = false
            contentOffset = .zero
            zoomToGalleries()
        }
        // Keep the map in the middle when it is smaller than the screen.
        mapImage.center = CGPoint(x: max(contentSize.width, bounds.width) / 2,
                                  y: max(contentSize.height, bounds.height) / 2)
    }

    // Zoom in so this floor's galleries fill the screen.
    // MoMA's pictures are wide, and the galleries are only on one side.
    private func zoomToGalleries() {
        if rooms.isEmpty {
            return
        }
        // A picture that is close to square already fits the screen.
        if mapImage.bounds.width < mapImage.bounds.height * 2 {
            return
        }
        var minX = 1.0
        var minY = 1.0
        var maxX = 0.0
        var maxY = 0.0
        for room in rooms {
            for ring in room.rings {
                for point in ring {
                    minX = min(minX, point[0])
                    minY = min(minY, point[1])
                    maxX = max(maxX, point[0])
                    maxY = max(maxY, point[1])
                }
            }
        }
        // Leave some space around the galleries.
        let margin = 0.04
        let width = mapImage.bounds.width
        let height = mapImage.bounds.height
        let area = CGRect(x: (minX - margin) * width, y: (minY - margin) * height,
                          width: (maxX - minX + margin * 2) * width,
                          height: (maxY - minY + margin * 2) * height)
        zoom(to: area, animated: false)
    }

    // Room points are fractions of the picture, so multiply by its size.
    static func path(_ rings: [[[Double]]], size: CGSize) -> CGPath {
        let path = CGMutablePath()
        for ring in rings {
            guard let first = ring.first else { continue }
            path.move(to: CGPoint(x: first[0] * size.width, y: first[1] * size.height))
            for point in ring.dropFirst() {
                path.addLine(to: CGPoint(x: point[0] * size.width, y: point[1] * size.height))
            }
            path.closeSubpath()
        }
        return path
    }

    // The picture already shows every gallery, so only draw what changes:
    // black for checked-in galleries, and an outline for route and selected ones.
    func drawRooms(_ rooms: [MapRoom], routeIDs: [String], checkedIn: [String], selectedID: String?) {
        self.rooms = rooms
        roomLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        for room in rooms {
            let done = checkedIn.contains(room.id)
            let route = routeIDs.contains(room.id)
            let selected = room.id == selectedID
            if !done && !route && !selected {
                continue
            }
            let shape = CAShapeLayer()
            shape.path = Self.path(room.rings, size: mapImage.bounds.size)
            shape.fillColor = done ? UIColor(white: 0.15, alpha: 0.85).cgColor : UIColor.clear.cgColor
            shape.strokeColor = UIColor.black.cgColor
            // The picture is much bigger than the screen, so lines are thick here.
            shape.lineWidth = selected ? 12 : 5
            roomLayer.addSublayer(shape)
        }
    }
}
