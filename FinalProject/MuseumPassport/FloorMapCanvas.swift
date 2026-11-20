import SwiftUI
import UIKit

// Shows a museum's own map picture (MoMA and the Guggenheim) with pinch to zoom.
// UIScrollView handles the zooming.
// https://developer.apple.com/documentation/uikit/uiscrollview
struct FloorMapCanvas: UIViewRepresentable {
    let floor: MuseumFloor

    func makeUIView(context: Context) -> MuseumMapScrollView {
        let view = MuseumMapScrollView()
        view.delegate = context.coordinator
        return view
    }

    func updateUIView(_ view: MuseumMapScrollView, context: Context) {
        view.show(floor: floor)
        view.mapImage.accessibilityLabel = "Museum map, \(floor.name). Pinch to zoom."
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator: NSObject, UIScrollViewDelegate {
        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            (scrollView as? MuseumMapScrollView)?.mapImage
        }
    }
}

class MuseumMapScrollView: UIScrollView {
    let mapImage = UIImageView()
    private var floorID = ""
    private var previousSize = CGSize.zero
    private var needsFit = true

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        mapImage.isAccessibilityElement = true
        addSubview(mapImage)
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
        }
        // Keep the map in the middle when it is smaller than the screen.
        mapImage.center = CGPoint(x: max(contentSize.width, bounds.width) / 2,
                                  y: max(contentSize.height, bounds.height) / 2)
    }
}
