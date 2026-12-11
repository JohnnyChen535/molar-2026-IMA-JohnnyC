// The city map, drawn like a page in a notebook.
// Map and annotation reference:
// https://developer.apple.com/documentation/mapkit/mapkit-for-swiftui
import SwiftUI
import MapKit

struct CityMapView: View {
    @Environment(PassportStore.self) private var passport
    @EnvironmentObject private var location: LocationModel
    @State private var showSidebar = false
    @State private var selectedPlace: Museum?
    // The arrival card stays closed for a place after you close it.
    @State private var closedPlaceID = ""
    // Where each place's pin is on the screen, by place id.
    @State private var pinPoints: [String: CGPoint] = [:]
    // Wide enough to show the Manhattan museums and 370 Jay Street in Brooklyn.
    @State private var position = MapCameraPosition.region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.738, longitude: -73.973),
        span: MKCoordinateSpan(latitudeDelta: 0.15, longitudeDelta: 0.09)))

    var body: some View {
        ZStack(alignment: .leading) {
            notebookMap
                .ignoresSafeArea()

            VStack {
                topBar
                Spacer()
                if let place = location.nearbyPlace, place.id != closedPlaceID {
                    arrivalCard(place)
                }
            }
            .padding()

            if showSidebar {
                // Tap outside the sidebar to close it.
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation { showSidebar = false }
                    }
                sidebar
                    .transition(.move(edge: .leading))
            }
        }
        // Paper is always light. In dark mode the map itself turns dark,
        // and the ink tint would cover it completely.
        .environment(\.colorScheme, .light)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(item: $selectedPlace) { MuseumView(museum: $0) }
        .onAppear { location.start() }
    }

    // The map is turned gray, then tinted with the ink and paper colors.
    private var notebookMap: some View {
        MapReader { proxy in
            Map(position: $position) {
                UserAnnotation()
            }
            .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
            .grayscale(1)
            // The map's colors are all light. Darken them first, then raise the contrast,
            // so water becomes dark ink, parks a middle tone, and land stays paper.
            .brightness(-0.35)
            .contrast(3)
            // Screen turns the black lines into the ink color.
            .overlay(NotebookStyle.ink.blendMode(.screen).allowsHitTesting(false))
            // Multiply turns the white areas into the paper color.
            .overlay(NotebookStyle.paper.blendMode(.multiply).allowsHitTesting(false))
            .overlay(PaperGrid(color: NotebookStyle.ink).allowsHitTesting(false))
            // Every time the map moves, work out where the pins belong.
            .onMapCameraChange(frequency: .continuous) { _ in
                placePins(proxy)
            }
            // The pins are drawn on top of the tinted map, so their labels stay black.
            .overlay {
                ForEach(MuseumData.places) { place in
                    if let point = pinPoints[place.id] {
                        pin(place)
                            .position(x: point.x, y: point.y)
                    }
                }
            }
        }
    }

    // The proxy turns each place's coordinate into a point on the screen.
    private func placePins(_ proxy: MapProxy) {
        var points: [String: CGPoint] = [:]
        for place in MuseumData.places {
            let coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
            if let point = proxy.convert(coordinate, to: .local) {
                points[place.id] = point
            }
        }
        pinPoints = points
    }

    // A pin is a round icon with the place's name next to it.
    // Three museums sit close together around Central Park, so their names
    // go on different sides and do not cover each other.
    // A frame with no size puts one edge of the pin on the map point,
    // and the offset of 17 moves the middle of the 34-point icon onto it.
    @ViewBuilder
    private func pin(_ place: Museum) -> some View {
        if place.id == "amnh" {
            // West of the park: the name goes on the left.
            Button {
                selectedPlace = place
            } label: {
                HStack(spacing: 2) {
                    pinName(place)
                    pinIcon(place)
                }
            }
            .fixedSize()
            .frame(width: 0, height: 0, alignment: .trailing)
            .offset(x: 17)
        } else if place.id == "guggenheim" {
            // Just north of the Met: the name goes above.
            Button {
                selectedPlace = place
            } label: {
                VStack(spacing: 0) {
                    pinName(place)
                    pinIcon(place)
                }
            }
            .fixedSize()
            .frame(width: 0, height: 0, alignment: .bottom)
            .offset(y: 17)
        } else {
            Button {
                selectedPlace = place
            } label: {
                VStack(spacing: 0) {
                    pinIcon(place)
                    pinName(place)
                }
            }
            .fixedSize()
            .frame(width: 0, height: 0, alignment: .top)
            .offset(y: -17)
        }
    }

    private func pinIcon(_ place: Museum) -> some View {
        Image(systemName: icon(for: place))
            .foregroundStyle(NotebookStyle.paper)
            .frame(width: 34, height: 34)
            .background(NotebookStyle.ink, in: Circle())
    }

    private func pinName(_ place: Museum) -> some View {
        Text(place.name)
            .font(NotebookStyle.font(13))
            .foregroundStyle(.black)
            .padding(.horizontal, 6)
            .background(NotebookStyle.paper, in: Capsule())
            .overlay(Capsule().stroke(NotebookStyle.ink, lineWidth: 1))
    }

    private var topBar: some View {
        HStack {
            Button {
                withAnimation { showSidebar = true }
            } label: {
                Image(systemName: "list.bullet")
                    .frame(width: 44, height: 44)
                    .background(NotebookStyle.paper, in: Circle())
                    .overlay(Circle().stroke(NotebookStyle.ink, lineWidth: 1.5))
            }
            .accessibilityLabel("Show places")

            Text("New York")
                .font(NotebookStyle.font(26))
                .padding(.horizontal, 12)
                .background(NotebookStyle.paper, in: Capsule())
                .overlay(Capsule().stroke(NotebookStyle.ink, lineWidth: 1.5))

            Spacer()

            Button {
                location.start()
                // Move the map to where you are.
                if let current = location.location {
                    withAnimation {
                        position = .region(MKCoordinateRegion(
                            center: current.coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)))
                    }
                }
            } label: {
                Image(systemName: "location")
                    .frame(width: 44, height: 44)
                    .background(NotebookStyle.paper, in: Circle())
                    .overlay(Circle().stroke(NotebookStyle.ink, lineWidth: 1.5))
            }
            .accessibilityLabel("Show my location")
        }
        // Text and icons in the boxes are black. Borders keep the ink color.
        .foregroundStyle(.black)
    }

    // Shown when you are within the arrival distance of a place.
    private func arrivalCard(_ place: Museum) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("You have arrived at")
                    .font(NotebookStyle.font(15))
                Spacer()
                Button {
                    closedPlaceID = place.id
                } label: {
                    Image(systemName: "xmark")
                }
                .accessibilityLabel("Close")
            }
            Text(place.name)
                .font(NotebookStyle.font(26))

            if !MuseumData.areas(for: place.id).isEmpty {
                // Museums with a route open their gallery map.
                Button("Open galleries") { selectedPlace = place }
                    .font(NotebookStyle.font(18))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .overlay(Capsule().stroke(NotebookStyle.ink, lineWidth: 1.5))
            } else if passport.isCheckedIn(place.id) {
                Label("Checked in", systemImage: "checkmark.circle.fill")
                    .font(NotebookStyle.font(18))
            } else {
                Button("Check in") { passport.checkIn(place.id) }
                    .font(NotebookStyle.font(18))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .overlay(Capsule().stroke(NotebookStyle.ink, lineWidth: 1.5))
            }
        }
        // Text and icons in the boxes are black. Borders keep the ink color.
        .foregroundStyle(.black)
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(NotebookStyle.paper, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(NotebookStyle.ink, lineWidth: 1.5))
    }

    // The list of places, on a strip of paper that slides in from the left.
    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Places")
                .font(NotebookStyle.font(30))
                .padding(.horizontal)
                .padding(.top, 8)

            ForEach(MuseumData.places) { place in
                Button {
                    showSidebar = false
                    selectedPlace = place
                } label: {
                    HStack {
                        Image(systemName: passport.hasStamp(place) ? "checkmark.seal.fill" : icon(for: place))
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(place.name)
                                .font(NotebookStyle.font(20))
                            if let distance = location.distance(to: place) {
                                Text(distance).font(NotebookStyle.font(14)).opacity(0.7)
                            } else {
                                Text(place.neighborhood).font(NotebookStyle.font(14)).opacity(0.7)
                            }
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                // A ruled line under each row.
                Rectangle()
                    .fill(NotebookStyle.ink.opacity(0.3))
                    .frame(height: 1)
            }
            Spacer()
        }
        // Text and icons in the boxes are black. Borders keep the ink color.
        .foregroundStyle(.black)
        .frame(width: 280)
        .frame(maxHeight: .infinity)
        .background(NotebookStyle.paper)
        .overlay(PaperGrid(color: NotebookStyle.ink).allowsHitTesting(false))
        .overlay(alignment: .trailing) {
            Rectangle().fill(NotebookStyle.ink).frame(width: 1.5)
        }
    }

    private func icon(for place: Museum) -> String {
        if place.id == MuseumData.demoPlace.id {
            return "mappin"
        }
        return "building.columns"
    }
}
