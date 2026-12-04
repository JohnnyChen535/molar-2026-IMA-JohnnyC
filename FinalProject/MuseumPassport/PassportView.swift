import SwiftUI

struct PassportView: View {
    @Environment(PassportStore.self) private var passport
    @Environment(AccountStore.self) private var account

    var body: some View {
        List {
            Section("Stamps \(passport.stampCount) / 3") {
                ForEach(MuseumData.museums) { museum in
                    NavigationLink {
                        MuseumView(museum: museum)
                    } label: {
                        HStack {
                            Image(systemName: passport.hasStamp(museum) ? "checkmark.seal.fill" : "seal")
                                .font(.title2)
                            Text(museum.name)
                            Spacer()
                            Text(stampText(museum)).foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("Achievements \(passport.earnedAchievementCount) / \(passport.achievements.count)") {
                ForEach(passport.achievements) { achievement in
                    HStack {
                        Image(systemName: achievement.earned ? "rosette" : "circle.dotted")
                        Text("\(achievement.kind): \(achievement.title)")
                        Spacer()
                        if achievement.earned {
                            Image(systemName: "checkmark")
                        } else {
                            Text("\(achievement.progress) / \(achievement.goal)").foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(achievement.earned ? .primary : .secondary)
                }
            }

            Section("Records") {
                ForEach(MuseumData.museums) { museum in
                    HStack {
                        Text("Time at \(museum.name)")
                        Spacer()
                        Text(timeText(passport.minutes(at: museum.id))).foregroundStyle(.secondary)
                    }
                }
                HStack {
                    Text("Artworks")
                    Spacer()
                    Text("\(passport.artworkCount) / \(MuseumData.areas.count)").foregroundStyle(.secondary)
                }
                HStack {
                    Text("Galleries")
                    Spacer()
                    Text("\(passport.galleryTotal) / \(FloorMapData.shared.rooms.count)").foregroundStyle(.secondary)
                }
            }

            Section("Ranking") {
                NavigationLink {
                    AccountView()
                } label: {
                    Label(account.isSignedIn ? account.name : "Sign in to join the ranking",
                          systemImage: "person.crop.circle")
                }
                // The ranking compares everyone who has an account.
                if account.isSignedIn {
                    ForEach(RankingKind.allCases, id: \.self) { kind in
                        NavigationLink {
                            RankingView(kind: kind)
                        } label: {
                            HStack {
                                Text(kind.rawValue)
                                Spacer()
                                if account.place(in: kind) > 0 {
                                    Text("#\(account.place(in: kind)) of \(account.visitors.count)")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }

            // One section of artwork cards for each museum that has a route.
            ForEach(MuseumData.museums) { museum in
                if !MuseumData.areas(for: museum.id).isEmpty {
                    Section("\(museum.name) artwork cards") {
                        ForEach(MuseumData.areas(for: museum.id)) { area in
                            if passport.isCheckedIn(area.id) {
                                // A collected card opens to show the artwork.
                                NavigationLink {
                                    ArtworkCardView(area: area)
                                } label: {
                                    Label(area.artwork, systemImage: "photo.artframe")
                                }
                            } else {
                                Label("Check in at Gallery \(area.number)", systemImage: "questionmark.square.dashed")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            Section("Check-ins") {
                if passport.progress.checkIns.isEmpty {
                    Text("No check-ins yet.").foregroundStyle(.secondary)
                }
                ForEach(passport.progress.checkIns) { checkIn in
                    HStack {
                        Text(MuseumData.placeName(checkIn.placeID))
                        Spacer()
                        Text(checkIn.date, format: .dateTime.month().day().hour().minute())
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Passport")
        .toolbar {
            NavigationLink {
                AccountView()
            } label: {
                Image(systemName: account.isSignedIn ? "person.crop.circle.fill" : "person.crop.circle")
            }
            .accessibilityLabel("Account")
        }
        // Save your numbers online and load the ranking when the page opens.
        .task { await account.sync(passport) }
    }

    private func stampText(_ museum: Museum) -> String {
        let total = MuseumData.areas(for: museum.id).count
        if total > 0 {
            return "\(passport.galleryCount(for: museum.id)) / \(total) galleries"
        }
        return passport.hasStamp(museum) ? "Checked in" : "Not yet"
    }
}

// The artwork part of a card: title, artist, date, a short introduction,
// and a detail to look for in person.
struct ArtworkSection: View {
    let area: ExhibitionArea

    var body: some View {
        Section("Artwork") {
            Text(area.artwork).font(.headline)
            Text("\(area.artist), \(area.date)").foregroundStyle(.secondary)
            Text(area.about)
            Label(area.observation, systemImage: "eye")
            if let url = URL(string: area.artworkSource) {
                Link("Collection record", destination: url)
            }
        }
    }
}

// A collected artwork card, opened from Passport.
struct ArtworkCardView: View {
    let area: ExhibitionArea

    var body: some View {
        List {
            ArtworkSection(area: area)
            Section {
                Text("\(MuseumData.museumName(area.museumID)), Gallery \(area.number)")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Artwork card")
        .navigationBarTitleDisplayMode(.inline)
    }
}
