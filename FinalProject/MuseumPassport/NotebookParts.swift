import SwiftUI

// Small hand-made pieces for the notebook pages in Passport.
// Shapes follow Apple's Shape and Path:
// https://developer.apple.com/documentation/swiftui/shape

// A pen line that sags a little in the middle, so it does not look printed.
struct PenLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                          control: CGPoint(x: rect.midX, y: rect.maxY))
        return path
    }
}

// A straight line across the middle. Drawn with a dash, it becomes a row of dots.
struct MiddleLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

// A slip of paper with a zigzag bottom edge, like a torn receipt.
struct ReceiptShape: Shape {
    func path(in rect: CGRect) -> Path {
        let tooth: CGFloat = 8
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - tooth))
        // Come back along the bottom in small teeth.
        var x = rect.maxX
        var down = true
        while x > 0 {
            x -= tooth
            path.addLine(to: CGPoint(x: max(x, 0), y: down ? rect.maxY : rect.maxY - tooth))
            down.toggle()
        }
        path.closeSubpath()
        return path
    }
}

// A section title underlined with a pen.
struct NotebookTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(NotebookStyle.font(26))
            .foregroundStyle(.black)
            .padding(.bottom, 4)
            .overlay(alignment: .bottom) {
                PenLine()
                    .stroke(NotebookStyle.ink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .frame(height: 5)
            }
    }
}

// A strip of see-through tape that holds a note or a card on the page.
struct Tape: View {
    var body: some View {
        Rectangle()
            .fill(NotebookStyle.ink.opacity(0.3))
            .frame(width: 56, height: 18)
            .rotationEffect(.degrees(-3))
    }
}

// A round ink stamp for one museum. Before it is earned, it is only a faint dashed outline.
struct StampMark: View {
    let name: String
    let detail: String
    let earned: Bool
    // A small turn, because nobody stamps perfectly straight.
    let turn: Double

    var body: some View {
        // Only the ink is faint before the stamp is earned. The words stay readable.
        let ink = NotebookStyle.ink.opacity(earned ? 1 : 0.5)
        ZStack {
            if earned {
                Circle().fill(NotebookStyle.ink.opacity(0.12))
            }
            Circle()
                .stroke(ink, style: StrokeStyle(lineWidth: 4, dash: earned ? [] : [7, 6]))
            Circle()
                .stroke(ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [1, 5]))
                .padding(9)
            VStack(spacing: 0) {
                Image(systemName: earned ? "checkmark.seal.fill" : "building.columns")
                    .font(.title)
                    .foregroundStyle(ink)
                Text(name)
                    .font(NotebookStyle.font(15))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(detail)
                    .font(NotebookStyle.font(14))
            }
            .foregroundStyle(.black.opacity(earned ? 1 : 0.7))
            .padding(.horizontal, 16)
        }
        .frame(width: 140, height: 140)
        // The whole circle can be tapped, not only the lines.
        .contentShape(Circle())
        .rotationEffect(.degrees(turn))
    }
}

// A checkbox drawn with a pen. The tick is bigger than the box, like a real one.
struct TickBox: View {
    let done: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3)
                .stroke(NotebookStyle.ink, lineWidth: 1.5)
                .frame(width: 20, height: 20)
                .rotationEffect(.degrees(3))
            if done {
                Image(systemName: "checkmark")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(NotebookStyle.ink)
                    .offset(x: 3, y: -4)
            }
        }
        .frame(width: 28, height: 28)
    }
}

// One card in a museum's album. A collected card is a small photo card taped
// on the page. A missing card is an empty dashed frame.
struct AlbumCard: View {
    let area: ExhibitionArea
    let collected: Bool
    let turn: Double

    var body: some View {
        VStack(spacing: 6) {
            if collected {
                Image(systemName: area.museumID == "amnh" ? "fossil.shell" : "photo.artframe")
                    .font(.title)
                    .foregroundStyle(NotebookStyle.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(NotebookStyle.ink.opacity(0.15))
                Text(area.artwork)
                    .font(NotebookStyle.font(13))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
            } else {
                Spacer(minLength: 0)
                Text("?")
                    .font(NotebookStyle.font(28))
                    .foregroundStyle(NotebookStyle.ink.opacity(0.5))
                Text(area.label)
                    .font(NotebookStyle.font(13))
                    .foregroundStyle(.black.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
            }
        }
        .padding(6)
        .frame(maxWidth: .infinity)
        .frame(height: 122)
        .background(collected ? NotebookStyle.slip : Color.clear)
        .overlay(Rectangle().stroke(NotebookStyle.ink,
                                    style: StrokeStyle(lineWidth: 1.5, dash: collected ? [] : [5, 4])))
        .overlay(alignment: .top) {
            if collected {
                Tape().offset(y: -10)
            }
        }
        .rotationEffect(.degrees(collected ? turn : 0))
    }
}
