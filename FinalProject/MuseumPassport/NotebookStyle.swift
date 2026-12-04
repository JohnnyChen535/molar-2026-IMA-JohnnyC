import SwiftUI

// Colors and fonts for the notebook look of the city map:
// cream paper with raw umber ink.
enum NotebookStyle {
    static let paper = Color(red: 0.96, green: 0.92, blue: 0.82)
    static let ink = Color(red: 0.42, green: 0.30, blue: 0.18)

    // A handwriting font that comes with iOS.
    static func font(_ size: CGFloat) -> Font {
        .custom("Noteworthy-Bold", size: size)
    }
}

// Faint grid lines, like graph paper.
struct PaperGrid: View {
    let color: Color

    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 26
            var path = Path()
            var x: CGFloat = 0
            while x < size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y: CGFloat = 0
            while y < size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            context.stroke(path, with: .color(color.opacity(0.14)), lineWidth: 0.5)
        }
    }
}
