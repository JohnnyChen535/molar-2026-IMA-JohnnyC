import SwiftUI

@main
struct MuseumPassportApp: App {
    @State private var passport = PassportStore()
    @State private var account = AccountStore()
    @StateObject private var location = LocationModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(passport)
                .environment(account)
                .environmentObject(location)
        }
    }
}
