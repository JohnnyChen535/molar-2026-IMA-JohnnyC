import SwiftUI

struct ContentView: View {
    @Environment(PassportStore.self) private var passport

    var body: some View {
        TabView {
            NavigationStack {
                CityMapView()
            }
            .tabItem { Label("Explore", systemImage: "map") }

            NavigationStack {
                PassportView()
            }
            .tabItem { Label("Passport", systemImage: "book.closed") }
        }
        .tint(.primary)
        // The phone gives a short tap when a check-in is added, but not when one is undone.
        // https://developer.apple.com/documentation/swiftui/view/sensoryfeedback(trigger:_:)
        .sensoryFeedback(trigger: passport.progress.checkIns.count) { before, after in
            if after > before {
                return .success
            }
            return nil
        }
        .alert("Museum Passport", isPresented: Binding(
            get: { !passport.message.isEmpty },
            set: { if !$0 { passport.message = "" } }
        )) {
            Button("OK") { passport.message = "" }
        } message: {
            Text(passport.message)
        }
    }
}
