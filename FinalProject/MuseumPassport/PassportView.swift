import SwiftUI

struct PassportView: View {
    @Environment(PassportStore.self) private var passport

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

            Section("Artwork cards") {
                ForEach(MuseumData.areas) { area in
                    if let artwork = area.artwork {
                        HStack {
                            Image(systemName: passport.isCheckedIn(area.id) ? "photo.artframe" : "questionmark.square.dashed")
                            if passport.isCheckedIn(area.id) {
                                Text(artwork)
                            } else {
                                Text("Check in at \(area.name)").foregroundStyle(.secondary)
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
    }

    private func stampText(_ museum: Museum) -> String {
        let total = MuseumData.areas(for: museum.id).count
        if total > 0 {
            return "\(passport.galleryCount(for: museum.id)) / \(total) galleries"
        }
        return passport.hasStamp(museum) ? "Checked in" : "Not yet"
    }
}
