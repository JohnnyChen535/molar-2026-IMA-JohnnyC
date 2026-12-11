import SwiftUI

// What a ranking compares.
enum RankingKind: String, CaseIterable {
    case artworks = "Artworks collected"
    case galleries = "Galleries visited"
    case time = "Time in museums"
}

// One visitor's numbers. The id is the account's user id.
struct Visitor: Identifiable {
    let id: String
    let name: String
    let artworks: Int
    let galleries: Int
    let minutes: Int

    func value(for kind: RankingKind) -> Int {
        if kind == .artworks { return artworks }
        if kind == .galleries { return galleries }
        return minutes
    }
}

// The ranking of everyone who has an account, written on ruled notebook lines.
struct RankingView: View {
    let kind: RankingKind
    @Environment(AccountStore.self) private var account
    @Environment(PassportStore.self) private var passport

    var body: some View {
        let visitors = account.sorted(by: kind)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                NotebookTitle(text: kind.rawValue)
                    .padding(.bottom, 12)
                if account.message != "" {
                    Text(account.message)
                        .font(NotebookStyle.font(16))
                        .foregroundStyle(.red)
                        .padding(.bottom, 8)
                }
                if visitors.isEmpty && account.isBusy {
                    ProgressView()
                }
                ForEach(0..<visitors.count, id: \.self) { index in
                    let isMe = visitors[index].id == account.userID
                    HStack(spacing: 10) {
                        // The place number, circled with a pen for the top three.
                        Text("\(index + 1)")
                            .font(NotebookStyle.font(17))
                            .frame(width: 30, height: 30)
                            .overlay(Circle().stroke(NotebookStyle.ink, lineWidth: index < 3 ? 1.5 : 0))
                        // Your own row is marked with a highlighter.
                        Text(visitors[index].name)
                            .font(NotebookStyle.font(18))
                            .padding(.horizontal, 4)
                            .background(NotebookStyle.ink.opacity(isMe ? 0.2 : 0),
                                        in: RoundedRectangle(cornerRadius: 4))
                        Spacer()
                        Text(valueText(visitors[index]))
                            .font(NotebookStyle.font(17))
                    }
                    .foregroundStyle(.black)
                    .frame(minHeight: 44)
                    .accessibilityElement(children: .combine)
                    // A ruled line under each row.
                    Rectangle()
                        .fill(NotebookStyle.ink.opacity(0.3))
                        .frame(height: 1)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // The grid covers the whole screen, even when the list is short.
        .background(PaperGrid(color: NotebookStyle.ink).ignoresSafeArea())
        .background(NotebookStyle.paper)
        // Paper is always light, like the Passport page.
        .environment(\.colorScheme, .light)
        .navigationTitle("Ranking")
        .navigationBarTitleDisplayMode(.inline)
        // Save your numbers and load everyone's when the page opens,
        // and again when you pull down.
        .task { await account.sync(passport) }
        .refreshable { await account.sync(passport) }
    }

    private func valueText(_ visitor: Visitor) -> String {
        if kind == .time {
            return timeText(visitor.minutes)
        }
        return "\(visitor.value(for: kind))"
    }
}
