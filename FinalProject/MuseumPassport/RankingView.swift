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

// The ranking of everyone who has an account.
struct RankingView: View {
    let kind: RankingKind
    @Environment(AccountStore.self) private var account
    @Environment(PassportStore.self) private var passport

    var body: some View {
        let visitors = account.sorted(by: kind)
        List {
            if account.message != "" {
                Text(account.message).foregroundStyle(.red)
            }
            if visitors.isEmpty && account.isBusy {
                ProgressView()
            }
            ForEach(0..<visitors.count, id: \.self) { index in
                HStack {
                    Text("\(index + 1)")
                        .frame(width: 28, alignment: .leading)
                    Text(visitors[index].name)
                    Spacer()
                    Text(valueText(visitors[index]))
                        .foregroundStyle(.secondary)
                }
                // Your own row is bold.
                .fontWeight(visitors[index].id == account.userID ? .bold : .regular)
            }
        }
        .navigationTitle(kind.rawValue)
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
