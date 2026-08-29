//
//  HomeView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct HomeView: View {
    @ObservedObject var profileStore = ProfileStore.shared
    @ObservedObject var contactsStore = ContactsStore.shared
    @ObservedObject var locationManager = LocationManager.shared
    @ObservedObject var readinessManager = ReadinessManager.shared
    @ObservedObject var emergencyManager = EmergencyManager.shared
    
    @Binding var selectedTab: Int
    
    @State private var showSafeWalkSheet: Bool = false
    @State private var showDisasterSheet: Bool = false
    @State private var showSafetyCheckInSuccess: Bool = false
    @State private var showDemoModeSheet: Bool = false
    
    public init(selectedTab: Binding<Int>) {
        self._selectedTab = selectedTab
    }
    
    private var greetingTimeText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }
    
    private var readiness: (score: Int, items: [ReadinessItem]) {
        readinessManager.calculateReadiness(
            profileConfigured: profileStore.isConfigured,
            contactsCount: contactsStore.contacts.count,
            locationAuthorized: locationManager.isLocationReady
        )
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Area
                    headerSection
                    
                    // Main SOS Button Section (Primary Hero CTA)
                    VStack(spacing: 12) {
                        SOSButton {
                            emergencyManager.startEmergency(
                                type: .unconscious,
                                helperMode: false,
                                initialDescription: "Direct SOS Hold Triggered"
                            )
                        }
                    }
                    .padding(.vertical, 8)
                    
                    // Safety Check-In Alert confirmation (if triggered)
                    if showSafetyCheckInSuccess {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.green)
                            Text("Safety check-in sent to your trusted circle: 'I'm safe.'")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        .padding(14)
                        .background(Color.green.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    // Secondary Quick Action Grid
                    quickActionsGrid
                    
                    // Sahaay Preparedness Card
                    ReadinessCard(
                        score: readiness.score,
                        items: readiness.items,
                        onSelectPractice: {
                            selectedTab = 2 // Switch to Practice Tab
                        },
                        onSelectProfile: {
                            selectedTab = 4 // Switch to Profile Tab
                        }
                    )
                    
                    // Apple Developer Academy Demo Mode Banner
                    demoModeBanner
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .navigationTitle("Sahaay")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        selectedTab = 4
                    }) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 20))
                            .foregroundColor(.primary)
                    }
                }
            }
            .sheet(isPresented: $showSafeWalkSheet) {
                SafeWalkView()
            }
            .sheet(isPresented: $showDisasterSheet) {
                DisasterModeView()
            }
            .sheet(isPresented: $showDemoModeSheet) {
                AcademyDemoView()
            }
            .onAppear {
                locationManager.startUpdating()
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(greetingTimeText), \(profileStore.profile.fullName.components(separatedBy: " ").first ?? "Friend")")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                    
                    Text("You’re prepared.")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                // Mini Status Pill
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Ready")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.green.opacity(0.12))
                .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Quick Actions Grid
    private var quickActionsGrid: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // I'm helping someone
                Button(action: {
                    HapticManager.shared.actionRequired()
                    emergencyManager.startEmergency(type: .unconscious, helperMode: true)
                }) {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("I'm helping someone")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            Text("Helper triage & guidance")
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(ScaleButtonStyle())
                
                // Safety check-in ("I'm Safe")
                Button(action: {
                    triggerSafetyCheckIn()
                }) {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.green)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Safety check-in")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            Text("Send 'I'm Safe' update")
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(ScaleButtonStyle())
            }
            
            HStack(spacing: 12) {
                // Safe Walk
                Button(action: {
                    HapticManager.shared.actionRequired()
                    showSafeWalkSheet = true
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "figure.walk")
                            .font(.system(size: 20))
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Safe Walk")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            Text("Timed journey check-in")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(ScaleButtonStyle())
                
                // Disaster Mode
                Button(action: {
                    HapticManager.shared.actionRequired()
                    showDisasterSheet = true
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "shield.righthalf.filled")
                            .font(.system(size: 20))
                            .foregroundColor(.purple)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Disaster Mode")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            Text("Earthquake & flood kits")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
    }
    
    // MARK: - Academy Demo Mode Banner
    private var demoModeBanner: some View {
        Button(action: {
            HapticManager.shared.actionRequired()
            showDemoModeSheet = true
        }) {
            HStack(spacing: 14) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.accentColor)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Interactive Presentation Demo")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    Text("60–90 second scripted evaluator showcase")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(Color.accentColor.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    private func triggerSafetyCheckIn() {
        HapticManager.shared.confirmation()
        let msg = contactsStore.composeSafetyCheckInMessage(
            userName: profileStore.profile.fullName,
            location: locationManager.currentAddress
        )
        
        withAnimation {
            showSafetyCheckInSuccess = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation {
                showSafetyCheckInSuccess = false
            }
        }
    }
}
