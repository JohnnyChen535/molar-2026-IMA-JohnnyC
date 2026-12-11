import SwiftUI

// The Passport tab, drawn like a travel notebook. You turn its pages left and right.
// Each page has its own look: ink stamps, a pen checklist, a receipt with a
// taped note, card albums, and a diary.
// Paging TabView: https://developer.apple.com/documentation/swiftui/pagetabviewstyle
struct PassportView: View {
    @Environment(PassportStore.self) private var passport
    @Environment(AccountStore.self) private var account
    // The page that is open, counted from 0.
    @State private var page = 0

    // Small turns, in degrees, so things look placed by hand. They repeat in order.
    private let turns: [Double] = [-5, 4, 3, -4, 2, -3]
    // How many check-ins fit on one diary page.
    private let diaryRows = 12

    // The museums that have a route. Each one gets an album page.
    private var albumMuseums: [Museum] {
        var result: [Museum] = []
        for museum in MuseumData.museums {
            if !MuseumData.areas(for: museum.id).isEmpty {
                result.append(museum)
            }
        }
        return result
    }

    // The diary needs more pages as the check-ins grow. An empty diary still has one page.
    private var diaryPageCount: Int {
        let count = passport.progress.checkIns.count
        if count == 0 {
            return 1
        }
        return (count + diaryRows - 1) / diaryRows
    }

    // Stamps, achievements, and records come first, then the albums, then the diary.
    private var pageCount: Int {
        3 + albumMuseums.count + diaryPageCount
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            // The tags are the page numbers, so the arrows below can turn the page.
            TabView(selection: $page) {
                sheet(stampPage).tag(0)
                sheet(checklist).tag(1)
                sheet(recordsPage).tag(2)
                ForEach(0..<albumMuseums.count, id: \.self) { index in
                    sheet(albumPage(albumMuseums[index])).tag(3 + index)
                }
                ForEach(0..<diaryPageCount, id: \.self) { index in
                    sheet(diaryPage(index)).tag(3 + albumMuseums.count + index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            pageTurner
        }
        .background(PaperGrid(color: NotebookStyle.ink).ignoresSafeArea())
        .background(NotebookStyle.paper)
        // Paper is always light, like the city map.
        .environment(\.colorScheme, .light)
        .toolbar(.hidden, for: .navigationBar)
        // Undoing check-ins can remove the last diary page. Go back to a page that exists.
        .onChange(of: pageCount) { _, count in
            if page >= count {
                page = count - 1
            }
        }
        // Save your numbers online and load the ranking when the page opens.
        .task { await account.sync(passport) }
    }

    // One sheet of the notebook. It only scrolls on a phone too small to show it all.
    private func sheet(_ content: some View) -> some View {
        ScrollView {
            content
                .padding(.horizontal)
                .padding(.top, 6)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var header: some View {
        HStack {
            Text("Passport")
                .font(NotebookStyle.font(34))
                .foregroundStyle(.black)
            Spacer()
            NavigationLink {
                AccountView()
            } label: {
                Image(systemName: account.isSignedIn ? "person.fill" : "person")
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .background(NotebookStyle.paper, in: Circle())
                    .overlay(Circle().stroke(NotebookStyle.ink, lineWidth: 1.5))
            }
            .accessibilityLabel("Account")
        }
        .padding(.horizontal)
    }

    // The page number at the foot of the notebook, with arrows for turning the page.
    // The arrows jump straight to the page. With an animation, a touch in the middle
    // of it could leave the wrong page showing.
    private var pageTurner: some View {
        HStack(spacing: 18) {
            Button {
                page -= 1
            } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 44, height: 36)
            }
            .disabled(page == 0)
            .accessibilityLabel("Previous page")

            Text("\(page + 1) / \(pageCount)")
                .font(NotebookStyle.font(17))
                .foregroundStyle(.black)
                .accessibilityLabel("Page \(page + 1) of \(pageCount)")

            Button {
                page += 1
            } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 44, height: 36)
            }
            .disabled(page >= pageCount - 1)
            .accessibilityLabel("Next page")
        }
        .tint(.black)
        .padding(.bottom, 4)
    }

    // Stamps: one round ink stamp for each museum, like a passport page.
    private var stampPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            NotebookTitle(text: "Stamps \(passport.stampCount) / \(MuseumData.museums.count)")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 30) {
                ForEach(0..<MuseumData.museums.count, id: \.self) { index in
                    let museum = MuseumData.museums[index]
                    NavigationLink {
                        MuseumView(museum: museum)
                    } label: {
                        StampMark(name: museum.name,
                                  detail: stampText(museum),
                                  earned: passport.hasStamp(museum),
                                  turn: turns[index % turns.count])
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(museum.name), \(stampText(museum))")
                }
            }
        }
    }

    // Achievements: a to-do list ticked off with a pen.
    // Earned lines are marked with a highlighter.
    private var checklist: some View {
        VStack(alignment: .leading, spacing: 10) {
            NotebookTitle(text: "Achievements \(passport.earnedAchievementCount) / \(passport.achievements.count)")
            VStack(spacing: 0) {
                ForEach(passport.achievements) { achievement in
                    HStack(spacing: 8) {
                        TickBox(done: achievement.earned)
                            .accessibilityHidden(true)
                        Text("\(achievement.kind): \(achievement.title)")
                            .font(NotebookStyle.font(16))
                            .foregroundStyle(achievement.earned ? .black : .black.opacity(0.6))
                            .padding(.horizontal, 4)
                            .background(NotebookStyle.ink.opacity(achievement.earned ? 0.18 : 0),
                                        in: RoundedRectangle(cornerRadius: 4))
                        Spacer()
                        if !achievement.earned {
                            Text("\(achievement.progress) / \(achievement.goal)")
                                .font(NotebookStyle.font(14))
                                .foregroundStyle(.black.opacity(0.6))
                        }
                    }
                    .frame(minHeight: 34)
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(achievement.earned ? "Earned" : "")
                    // A ruled line under each row.
                    Rectangle()
                        .fill(NotebookStyle.ink.opacity(0.3))
                        .frame(height: 1)
                }
            }
        }
    }

    // Records and ranking share a page.
    private var recordsPage: some View {
        VStack(spacing: 30) {
            receipt
            rankingNote
        }
        .padding(.top, 14)
    }

    // Records: a receipt glued on the page, with dots leading to each number.
    private var receipt: some View {
        VStack(spacing: 8) {
            Text("Records")
                .font(NotebookStyle.font(24))
            MiddleLine()
                .stroke(NotebookStyle.ink, style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
                .frame(height: 2)
            ForEach(MuseumData.museums) { museum in
                receiptRow("Time at \(museum.name)", timeText(passport.minutes(at: museum.id)))
            }
            receiptRow("Artworks", "\(passport.artworkCount) / \(MuseumData.areas.count)")
            receiptRow("Galleries", "\(passport.galleryTotal) / \(FloorMapData.shared.rooms.count)")
        }
        .foregroundStyle(.black)
        .padding(16)
        .padding(.bottom, 10)
        .background(ReceiptShape().fill(NotebookStyle.slip))
        .overlay(ReceiptShape().stroke(NotebookStyle.ink, lineWidth: 1))
        .padding(.horizontal, 12)
        .rotationEffect(.degrees(1))
    }

    private func receiptRow(_ name: String, _ value: String) -> some View {
        HStack(spacing: 6) {
            Text(name)
                .font(NotebookStyle.font(16))
                .lineLimit(1)
                .layoutPriority(1)
            // The dots fill the space between the name and the number.
            MiddleLine()
                .stroke(NotebookStyle.ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [1, 5]))
                .frame(height: 12)
            Text(value)
                .font(NotebookStyle.font(16))
                .lineLimit(1)
                .layoutPriority(1)
        }
        .accessibilityElement(children: .combine)
    }

    // Ranking: a darker note held on the page with a strip of tape.
    private var rankingNote: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Ranking")
                .font(NotebookStyle.font(24))
            NavigationLink {
                AccountView()
            } label: {
                noteRow(account.isSignedIn ? account.name : "Sign in to join the ranking", "")
            }
            .buttonStyle(.plain)
            // The ranking compares everyone who has an account.
            if account.isSignedIn {
                ForEach(RankingKind.allCases, id: \.self) { kind in
                    NavigationLink {
                        RankingView(kind: kind)
                    } label: {
                        noteRow(kind.rawValue, placeText(kind))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .foregroundStyle(.black)
        .padding(16)
        .padding(.top, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(NotebookStyle.note)
        .overlay(Rectangle().stroke(NotebookStyle.ink, lineWidth: 1))
        .overlay(alignment: .top) {
            Tape().offset(y: -10)
        }
        .padding(.horizontal, 6)
        .rotationEffect(.degrees(-1))
    }

    private func noteRow(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name)
                .font(NotebookStyle.font(17))
            Spacer()
            Text(value)
                .font(NotebookStyle.font(15))
            Image(systemName: "chevron.right")
                .font(.footnote)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 36)
        // Makes the empty middle of the row tappable too.
        .contentShape(Rectangle())
    }

    // "#2 of 5", or nothing before the ranking has loaded.
    private func placeText(_ kind: RankingKind) -> String {
        if account.place(in: kind) > 0 {
            return "#\(account.place(in: kind)) of \(account.visitors.count)"
        }
        return ""
    }

    // Cards: one album page for each museum that has a route.
    // Collected cards are taped in. Missing ones are empty frames.
    private func albumPage(_ museum: Museum) -> some View {
        let areas = albumOrder(MuseumData.areas(for: museum.id))
        return VStack(alignment: .leading, spacing: 18) {
            NotebookTitle(text: "\(museum.name) cards \(passport.galleryCount(for: museum.id)) / \(areas.count)")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                      spacing: 14) {
                ForEach(0..<areas.count, id: \.self) { index in
                    if passport.isCheckedIn(areas[index].id) {
                        // A collected card opens to show the artwork or exhibit.
                        NavigationLink {
                            ArtworkCardView(area: areas[index])
                        } label: {
                            AlbumCard(area: areas[index], collected: true,
                                      turn: turns[index % turns.count] / 2)
                        }
                        .buttonStyle(.plain)
                    } else {
                        AlbumCard(area: areas[index], collected: false, turn: 0)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel("Check in at \(areas[index].label)")
                    }
                }
            }
        }
    }

    // Collected cards come first in an album, then the empty frames.
    private func albumOrder(_ areas: [ExhibitionArea]) -> [ExhibitionArea] {
        var collected: [ExhibitionArea] = []
        var missing: [ExhibitionArea] = []
        for area in areas {
            if passport.isCheckedIn(area.id) {
                collected.append(area)
            } else {
                missing.append(area)
            }
        }
        return collected + missing
    }

    // Check-ins: a diary on ruled lines, a few rows on each page.
    // The day is written in the margin.
    private func diaryPage(_ number: Int) -> some View {
        let checkIns = passport.progress.checkIns
        // The rows on this page run from first up to, but not including, last.
        let first = number * diaryRows
        let last = min(first + diaryRows, checkIns.count)
        return VStack(alignment: .leading, spacing: 10) {
            NotebookTitle(text: "Check-ins")
            if checkIns.isEmpty {
                Text("No check-ins yet.")
                    .font(NotebookStyle.font(17))
                    .foregroundStyle(.black.opacity(0.6))
            } else {
                VStack(spacing: 0) {
                    ForEach(first..<last, id: \.self) { index in
                        HStack(spacing: 0) {
                            // The day is written at its first check-in, and at the top of each page.
                            if index == first || isNewDay(index) {
                                Text(checkIns[index].date, format: .dateTime.month().day())
                                    .font(NotebookStyle.font(14))
                                    .frame(width: 58, alignment: .leading)
                            } else {
                                Spacer().frame(width: 58)
                            }
                            Text(MuseumData.placeName(checkIns[index].placeID))
                                .font(NotebookStyle.font(16))
                                .padding(.leading, 12)
                            Spacer()
                            Text(checkIns[index].date, format: .dateTime.hour().minute())
                                .font(NotebookStyle.font(14))
                        }
                        .foregroundStyle(.black)
                        .frame(minHeight: 38)
                        .accessibilityElement(children: .combine)
                        Rectangle()
                            .fill(NotebookStyle.ink.opacity(0.3))
                            .frame(height: 1)
                    }
                }
                // The margin line of a ruled page.
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(NotebookStyle.ink)
                        .frame(width: 1.5)
                        .padding(.leading, 62)
                }
            }
        }
    }

    // True when this check-in is on a different day from the one before it.
    private func isNewDay(_ index: Int) -> Bool {
        if index == 0 {
            return true
        }
        let checkIns = passport.progress.checkIns
        return !Calendar.current.isDate(checkIns[index].date, inSameDayAs: checkIns[index - 1].date)
    }

    // The words on a stamp: "Stamped", the route progress, or "Not yet".
    private func stampText(_ museum: Museum) -> String {
        if passport.hasStamp(museum) {
            return "Stamped"
        }
        let total = MuseumData.areas(for: museum.id).count
        if total > 0 {
            return "\(passport.galleryCount(for: museum.id)) / \(total)"
        }
        return "Not yet"
    }
}

// The artwork part of a gallery's page: title, artist, date, a short introduction,
// and a detail to look for in person.
struct ArtworkSection: View {
    let area: ExhibitionArea

    var body: some View {
        Section(area.cardTitle) {
            Text(area.artwork).font(.headline)
            Text("\(area.artist), \(area.date)").foregroundStyle(.secondary)
            Text(area.about)
            Label(area.observation, systemImage: "eye")
            if let url = URL(string: area.artworkSource) {
                Link(area.museumID == "amnh" ? "Exhibit page" : "Collection record", destination: url)
            }
        }
    }
}

// A collected card, opened from Passport. It is a slip of paper in the notebook,
// with the detail to look for on a taped note.
struct ArtworkCardView: View {
    let area: ExhibitionArea

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(area.artwork)
                    .font(NotebookStyle.font(30))
                Text("\(area.artist), \(area.date)")
                    .font(NotebookStyle.font(16))
                    .opacity(0.7)
                PenLine()
                    .stroke(NotebookStyle.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(height: 5)
                Text(area.about)
                    .font(NotebookStyle.font(18))

                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "eye")
                    Text(area.observation)
                        .font(NotebookStyle.font(17))
                }
                .padding(14)
                .padding(.top, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(NotebookStyle.note)
                .overlay(alignment: .top) {
                    Tape().offset(y: -10)
                }
                .rotationEffect(.degrees(-1))
                .padding(.top, 10)

                Text("\(MuseumData.museumName(area.museumID)), \(area.label)")
                    .font(NotebookStyle.font(15))
                    .opacity(0.7)
                if let url = URL(string: area.artworkSource) {
                    Link(area.museumID == "amnh" ? "Exhibit page" : "Collection record", destination: url)
                        .font(NotebookStyle.font(17))
                        .underline()
                }
            }
            .foregroundStyle(.black)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(NotebookStyle.slip)
            .overlay(Rectangle().stroke(NotebookStyle.ink, lineWidth: 1))
            .padding()
        }
        // This page is short, so the grid covers the whole screen and stays still.
        .background(PaperGrid(color: NotebookStyle.ink).ignoresSafeArea())
        .background(NotebookStyle.paper)
        .environment(\.colorScheme, .light)
        .navigationTitle("\(area.cardTitle) card")
        .navigationBarTitleDisplayMode(.inline)
    }
}
