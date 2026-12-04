// Location updates while the app is open.
// https://developer.apple.com/documentation/corelocation/cllocationmanager
import CoreLocation
import Combine
import Foundation

class LocationModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var location: CLLocation?
    // The place you are standing at, or nil when you are not near any place.
    @Published var nearbyPlace: Museum?

    // How close counts as "arrived", in meters.
    // GPS is less exact near tall buildings, so this is wider than one building.
    static let arrivalDistance: Double = 150

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        // Only report again after moving 10 meters.
        manager.distanceFilter = 10
    }

    // Ask for permission the first time. After that, keep updating.
    func start() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
        } else {
            location = nil
            nearbyPlace = nil
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        location = latest

        // Find a place within the arrival distance.
        var found: Museum?
        for place in MuseumData.places {
            let placeLocation = CLLocation(latitude: place.latitude, longitude: place.longitude)
            if latest.distance(from: placeLocation) < Self.arrivalDistance {
                found = place
            }
        }
        // Only change the value when it is different, so the screen does not redraw for nothing.
        if found != nearbyPlace {
            nearbyPlace = found
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Keep the last known location. The map still works without it.
    }

    func distance(to museum: Museum) -> String? {
        guard let location else { return nil }
        let museumLocation = CLLocation(latitude: museum.latitude, longitude: museum.longitude)
        let meters = location.distance(from: museumLocation)
        if meters < 1000 {
            return String(format: "%.0f m", meters)
        }
        return String(format: "%.1f km", meters / 1000)
    }
}
