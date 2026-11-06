// Gesture reference: Apple's draggable view example.
// https://developer.apple.com/documentation/swiftui/composing-swiftui-gestures
// Board boundaries and relative positions are added for this project.

import SwiftUI

struct PhotoCardView: View {
    let photo: BoardPhoto
    let boardSize: CGSize
    let currentUserID: String
    let onMove: (Double, Double) -> Void

    @GestureState private var drag: PhotoDrag?
    @State private var dragOrigin = CGPoint.zero

    private let cardWidth: CGFloat = 96
    private let cardHeight: CGFloat = 116

    private var availableWidth: CGFloat {
        max(boardSize.width - cardWidth, 0)
    }

    private var availableHeight: CGFloat {
        max(boardSize.height - cardHeight, 0)
    }

    private var canMove: Bool {
        !currentUserID.isEmpty && photo.ownerID == currentUserID
    }

    private var savedPosition: CGPoint {
        CGPoint(
            x: CGFloat(photo.x) * availableWidth,
            y: CGFloat(photo.y) * availableHeight
        )
    }

    private var position: CGPoint {
        limitedPosition(
            origin: drag?.origin ?? savedPosition,
            translation: drag?.translation ?? .zero
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            AsyncImage(url: URL(string: photo.imageURL)) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else if phase.error != nil {
                    Image(systemName: "photo")
                } else {
                    ProgressView()
                }
            }
            .frame(width: cardWidth, height: cardWidth)
            .clipped()

            Text(photo.ownerName)
                .font(.caption)
                .lineLimit(1)
                .frame(width: cardWidth, height: 20)
        }
        .frame(width: cardWidth, height: cardHeight)
        .contentShape(Rectangle())
        .gesture(dragGesture)
        .allowsHitTesting(canMove)
        .position(x: position.x + cardWidth / 2, y: position.y + cardHeight / 2)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .global)
            .updating($drag) { value, state, _ in
                // Keep the starting position while dragging.
                if state == nil {
                    dragOrigin = savedPosition
                    state = PhotoDrag(origin: savedPosition, translation: value.translation)
                } else {
                    state?.translation = value.translation
                }
            }
            .onEnded { value in
                guard canMove else { return }
                let end = limitedPosition(origin: dragOrigin, translation: value.translation)
                let x = availableWidth > 0 ? Double(end.x / availableWidth) : 0
                let y = availableHeight > 0 ? Double(end.y / availableHeight) : 0
                onMove(x, y)
            }
    }

    private func limitedPosition(origin: CGPoint, translation: CGSize) -> CGPoint {
        CGPoint(
            x: min(max(origin.x + translation.width, 0), availableWidth),
            y: min(max(origin.y + translation.height, 0), availableHeight)
        )
    }
}

private struct PhotoDrag {
    let origin: CGPoint
    var translation: CGSize
}
