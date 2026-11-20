import SwiftUI

@main
struct MuseumPassportApp: App {
    @State private var passport = PassportStore()
    @StateObject private var location = LocationModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(passport)
                .environmentObject(location)
        }
    }
}
