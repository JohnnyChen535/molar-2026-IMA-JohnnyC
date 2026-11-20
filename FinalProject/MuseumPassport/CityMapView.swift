// Map and marker reference:
// https://developer.apple.com/documentation/mapkit/mapkit-for-swiftui
import SwiftUI
import MapKit

struct CityMapView: View {
    @Environment(PassportStore.self) private var passport
    @EnvironmentObject private var location: LocationModel
    @State private var selectedID: String?
    @State private var selectedMuseum: Museum?

    var body: some View {
        List {
            Section {
                cityMap
                    .listRowInsets(EdgeInsets())
            }

            Section("Museums") {
                ForEach(MuseumData.museums) { museum in
                    NavigationLink {
                        MuseumView(museum: museum)
                    } label: {
                        HStack {
                            Image(systemName: passport.hasStamp(museum) ? "checkmark.seal.fill" : "building.columns")
                            Text(museum.name)
                            Spacer()
                            if let distance = location.distance(to: museum) {
                                Text(distance).foregroundStyle(.secondary)
                            } else {
                                Text(museum.neighborhood).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("New York")
        .toolbar {
            Button {
                location.requestLocation()
            } label: {
                Image(systemName: "location")
            }
            .disabled(location.isUpdating)
            .accessibilityLabel("Use my location")
        }
        .navigationDestination(item: $selectedMuseum) { MuseumView(museum: $0) }
        .onChange(of: selectedMuseum) { _, museum in
            if museum == nil { selectedID = nil }
        }
    }

    private var cityMap: some View {
        Map(initialPosition: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 40.774, longitude: -73.97),
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.045)
        )), selection: $selectedID) {
            ForEach(MuseumData.museums) { museum in
                Marker(museum.name, systemImage: "building.columns", coordinate: CLLocationCoordinate2D(
                    latitude: museum.latitude, longitude: museum.longitude
                ))
                .tint(.black)
                .tag(museum.id)
            }
            UserAnnotation()
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        .frame(height: 300)
        .accessibilityLabel("Map of three museums in Manhattan")
        .onChange(of: selectedID) { _, id in
            for museum in MuseumData.museums {
                if museum.id == id {
                    selectedMuseum = museum
                }
            }
        }
    }
}
