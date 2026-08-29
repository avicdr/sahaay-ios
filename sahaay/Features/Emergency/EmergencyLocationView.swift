//
//  EmergencyLocationView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI
import MapKit

public struct EmergencyLocationView: View {
    @ObservedObject var locationManager = LocationManager.shared
    @ObservedObject var nearbyService = NearbyHelpService.shared
    
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var selectedFacility: EmergencyFacility?
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Interactive Map View
                ZStack(alignment: .topTrailing) {
                    Map(position: $cameraPosition) {
                        UserAnnotation()
                        
                        ForEach(nearbyService.facilities) { facility in
                            Marker(facility.name, systemImage: facility.category.icon, coordinate: facility.coordinate)
                                .tint(facility.category == .hospital ? .red : .blue)
                        }
                    }
                    .frame(height: 240)
                    
                    // Accuracy & status overlay badge
                    HStack(spacing: 6) {
                        Image(systemName: locationManager.isLocationReady ? "location.fill" : "location.slash")
                            .font(.system(size: 11))
                        Text(locationManager.locationStatusText)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.75))
                    .clipShape(Capsule())
                    .padding(12)
                }
                
                // Current Location Information Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("YOUR CURRENT LOCATION")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .foregroundColor(.secondary)
                                .tracking(0.5)
                            
                            Text(locationManager.currentAddress)
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                                .lineLimit(2)
                            
                            Text(locationManager.formattedCoordinates)
                                .font(.system(size: 13, weight: .medium, design: .monospaced))
                                .foregroundColor(.secondary)

                            Text(locationManager.locationDetailText)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(locationManager.isLocationFresh ? .green : .orange)
                        }
                        
                        Spacer()
                        
                        if let shareURL = locationManager.shareableMapsURL {
                            ShareLink(item: shareURL) {
                                Image(systemName: "square.and.arrow.up.fill")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(12)
                                    .background(Color.accentColor)
                                    .clipShape(Circle())
                            }
                        }
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemBackground))
                
                // Facility Category Selector Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(EmergencyFacility.FacilityCategory.allCases) { cat in
                            Button(action: {
                                HapticManager.shared.actionRequired()
                                Task {
                                    await nearbyService.searchNearby(category: cat, userLocation: locationManager.currentLocation)
                                }
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: cat.icon)
                                    Text(cat.rawValue)
                                }
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(nearbyService.selectedCategory == cat ? .white : .primary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(nearbyService.selectedCategory == cat ? Color.red : Color(.tertiarySystemBackground))
                                .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                
                // Facility List
                List {
                    Section {
                        ForEach(nearbyService.facilities) { facility in
                            facilityRow(facility: facility)
                        }
                    } footer: {
                        Text("Notice: Real-time bed availability & emergency department surge capacity must be confirmed directly with medical dispatch.")
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Nearby Emergency Help")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                locationManager.startUpdating()
                await nearbyService.searchNearby(category: .hospital, userLocation: locationManager.currentLocation)
            }
        }
    }
    
    private func facilityRow(facility: EmergencyFacility) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: facility.category.icon)
                .font(.system(size: 22))
                .foregroundColor(.red)
                .frame(width: 36)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(facility.name)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text(facility.address)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    Text(facility.formattedDistance)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    if let mins = facility.estimatedTravelMinutes {
                        Text("• ~\(mins) min drive")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Button(action: {
                openAppleMapsDirections(to: facility)
            }) {
                Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.accentColor)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func openAppleMapsDirections(to facility: EmergencyFacility) {
        let placemark = MKPlacemark(coordinate: facility.coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = facility.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
    }
}
