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
