// Reference: Apple's one-time location request and authorization examples.
// https://developer.apple.com/documentation/corelocation/cllocationmanager/requestlocation()
import CoreLocation
import Combine
import Foundation

class LocationModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var location: CLLocation?
    @Published var message = "Location is optional. You can browse without it."
    @Published var isUpdating = false

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestLocation() {
        guard !isUpdating else { return }
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            isUpdating = true
            message = "Finding your location…"
            manager.requestLocation()
        case .denied, .restricted:
            message = "Location access is off. You can still browse and record visits manually."
        @unknown default:
            message = "Location is unavailable."
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            requestLocation()
        } else if manager.authorizationStatus == .denied || manager.authorizationStatus == .restricted {
            location = nil
            isUpdating = false
            message = "Location access is off. You can still browse and record visits manually."
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        isUpdating = false
        guard let latest = locations.last, latest.horizontalAccuracy >= 0,
              abs(latest.timestamp.timeIntervalSinceNow) < 120 else {
            message = "A recent location is unavailable. Try again."
            return
        }
        location = latest
        message = "Approximate location. It does not verify museum entry."
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isUpdating = false
        message = "Could not find your location. You can try again or browse without it."
    }

    func distance(to museum: Museum) -> String? {
        guard let location else { return nil }
        let museumLocation = CLLocation(latitude: museum.latitude, longitude: museum.longitude)
        let meters = location.distance(from: museumLocation)
        if meters < 1000 {
            return String(format: "About %.0f m away", meters)
        }
        return String(format: "About %.1f km away", meters / 1000)
    }
}
