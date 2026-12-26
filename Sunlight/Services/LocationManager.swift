import CoreLocation
import Foundation
import Observation

// Add `NSLocationWhenInUseUsageDescription` before shipping.
// If you later request temporary full-accuracy upgrades, also add a purpose key to your Info.plist.
@MainActor
@Observable
final class LocationManager: NSObject {
    enum LocationError: LocalizedError {
        case servicesDisabled
        case permissionDenied
        case unableToDetermineLocation

        var errorDescription: String? {
            switch self {
            case .servicesDisabled:
                return "Location Services are turned off on this device."
            case .permissionDenied:
                return "Precise location permission is required to calculate local UV safely."
            case .unableToDetermineLocation:
                return "The app could not determine a precise location right now."
            }
        }
    }

    private let manager: CLLocationManager
    private var locationContinuation: CheckedContinuation<CLLocationCoordinate2D, Error>?

    var authorizationStatus: CLAuthorizationStatus
    var currentCoordinate: CLLocationCoordinate2D?
    var isLocating = false
    var lastErrorMessage: String?

    override init() {
        let manager = CLLocationManager()
        self.manager = manager
        self.authorizationStatus = manager.authorizationStatus
        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 50
    }

    func requestAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    func currentLocation() async throws -> CLLocationCoordinate2D {
        guard CLLocationManager.locationServicesEnabled() else {
            throw LocationError.servicesDisabled
        }

        if let currentCoordinate {
            return currentCoordinate
        }

        if let cachedCoordinate = manager.location?.coordinate {
            currentCoordinate = cachedCoordinate
            return cachedCoordinate
        }

        refreshAuthorizationStatus()
        isLocating = true

        return try await withCheckedThrowingContinuation { continuation in
            if let existingContinuation = locationContinuation {
                existingContinuation.resume(throwing: LocationError.unableToDetermineLocation)
            }

            locationContinuation = continuation

            switch authorizationStatus {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .restricted, .denied:
                failContinuation(with: LocationError.permissionDenied)
            case .authorizedAlways, .authorizedWhenInUse:
                manager.requestLocation()
            @unknown default:
                failContinuation(with: LocationError.unableToDetermineLocation)
            }
        }
    }

    func refreshAuthorizationStatus() {
        authorizationStatus = manager.authorizationStatus
    }

    private func handleAuthorizationChange() {
        refreshAuthorizationStatus()

        switch authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            if locationContinuation != nil {
                manager.requestLocation()
            }
        case .restricted, .denied:
            failContinuation(with: LocationError.permissionDenied)
        case .notDetermined:
            break
        @unknown default:
            failContinuation(with: LocationError.unableToDetermineLocation)
        }
    }

    private func handleLocationUpdate(_ locations: [CLLocation]) {
        guard let location = locations.last else {
            failContinuation(with: LocationError.unableToDetermineLocation)
            return
        }

        currentCoordinate = location.coordinate
        lastErrorMessage = nil
        isLocating = false

        locationContinuation?.resume(returning: location.coordinate)
        locationContinuation = nil
    }

    private func handleLocationFailure(_ error: Error) {
        lastErrorMessage = error.localizedDescription
        failContinuation(with: error)
    }

    private func failContinuation(with error: Error) {
        isLocating = false
        lastErrorMessage = error.localizedDescription
        locationContinuation?.resume(throwing: error)
        locationContinuation = nil
    }
}

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.handleAuthorizationChange()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            self.handleLocationUpdate(locations)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.handleLocationFailure(error)
        }
    }
}
