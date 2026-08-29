//
//  LocationManager.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import CoreLocation
import Combine

/// Live location tracking manager for emergency coordinate sharing,
/// accuracy radius estimation, and nearby emergency services geolocation.
public final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    public static let shared = LocationManager()
    
    @Published public var currentLocation: CLLocation?
    @Published public var currentAddress: String = "Locating address..."
    @Published public var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published public var isLocationReady: Bool = false
    @Published public var accuracyMeters: Double = 0.0
    @Published public var lastLocationUpdate: Date?
    
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var isGeocoding: Bool = false
    
    public override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.distanceFilter = 5.0
        locationManager.activityType = .otherNavigation
        authorizationStatus = locationManager.authorizationStatus
    }
    
    public func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    public func startUpdating() {
        if authorizationStatus == .notDetermined {
            requestPermission()
        }
        locationManager.startUpdatingLocation()
    }
    
    public func stopUpdating() {
        locationManager.stopUpdatingLocation()
    }
    
    // MARK: - Location URL Sharing
    public var shareableMapsURL: URL? {
        guard let loc = currentLocation else { return nil }
        return URL(string: "https://maps.apple.com/?ll=\(loc.coordinate.latitude),\(loc.coordinate.longitude)&q=Emergency+Location")
    }
    
    public var formattedCoordinates: String {
        guard let loc = currentLocation else { return "Unavailable" }
        return String(format: "%.4f° N, %.4f° E", loc.coordinate.latitude, loc.coordinate.longitude)
    }

    public var isLocationFresh: Bool {
        guard let lastLocationUpdate else { return false }
        return Date().timeIntervalSince(lastLocationUpdate) <= 120
    }

    public var locationStatusText: String {
        guard authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse else {
            return authorizationStatus == .denied || authorizationStatus == .restricted ? "Location permission unavailable" : "Location permission needed"
        }
        guard currentLocation != nil else { return "Finding your location…" }
        guard isLocationFresh else { return "Last known location is stale" }
        return "Current location available"
    }

    public var locationDetailText: String {
        guard let lastLocationUpdate else { return "No location has been received yet." }
        let timestamp = lastLocationUpdate.formatted(date: .omitted, time: .shortened)
        let accuracy = accuracyMeters > 0 ? " ±\(Int(accuracyMeters)) m" : ""
        return "Updated \(timestamp)\(accuracy)"
    }

    public var emergencyLocationDescription: String {
        guard currentLocation != nil else { return "Location unavailable — describe your location to emergency services." }
        let freshness = isLocationFresh ? "Current" : "Last known"
        return "\(freshness) location: \(currentAddress) (\(formattedCoordinates)); \(locationDetailText)."
    }
    
    // MARK: - CLLocationManagerDelegate
    public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.authorizationStatus = manager.authorizationStatus
            if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
                manager.startUpdatingLocation()
            } else {
                self.isLocationReady = false
            }
        }
    }
    
    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        Task { @MainActor in
            self.currentLocation = location
            self.accuracyMeters = location.horizontalAccuracy
            self.isLocationReady = location.horizontalAccuracy > 0
            self.lastLocationUpdate = location.timestamp
            
            // Reverse geocode if not already busy
            if !self.isGeocoding {
                self.reverseGeocode(location: location)
            }
        }
    }
    
    public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location manager error: \(error.localizedDescription)")
    }
    
    private func reverseGeocode(location: CLLocation) {
        isGeocoding = true
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            Task { @MainActor in
                self?.isGeocoding = false
                if let place = placemarks?.first {
                    var components: [String] = []
                    if let name = place.name { components.append(name) }
                    if let subLocality = place.subLocality { components.append(subLocality) }
                    if let locality = place.locality { components.append(locality) }
                    if let postalCode = place.postalCode { components.append(postalCode) }
                    
                    self?.currentAddress = components.isEmpty ? "Current Location" : components.joined(separator: ", ")
                } else {
                    self?.currentAddress = "Coordinates: \(String(format: "%.4f, %.4f", location.coordinate.latitude, location.coordinate.longitude))"
                }
            }
        }
    }
}
