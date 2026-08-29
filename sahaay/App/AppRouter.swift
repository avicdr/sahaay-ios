//
//  AppRouter.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct AppRouter: View {
    @ObservedObject var emergencyManager = EmergencyManager.shared
    @ObservedObject var profileStore = ProfileStore.shared
    @ObservedObject var contactsStore = ContactsStore.shared
    @State private var selectedTab: Int = 0
    
    public init() {}
    
    public var body: some View {
        Group {
            if emergencyManager.isEmergencyActive {
                // Focus Mode: Standard navigation completely disappears
                EmergencyContainerView()
            } else if !profileStore.isConfigured || contactsStore.contacts.isEmpty {
                EmergencySetupView()
            } else {
                // Calm Mode: Standard 5-tab navigation
                TabView(selection: $selectedTab) {
                    HomeView(selectedTab: $selectedTab)
                        .tabItem {
                            Label("Home", systemImage: "house.fill")
                        }
                        .tag(0)
                    
                    EmergencyContainerView()
                        .tabItem {
                            Label("Emergency", systemImage: "cross.case.fill")
                        }
                        .tag(1)
                    
                    PracticeListView()
                        .tabItem {
                            Label("Practice", systemImage: "brain.head.profile")
                        }
                        .tag(2)
                    
                    HistoryView()
                        .tabItem {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                        .tag(3)
                    
                    ProfileView()
                        .tabItem {
                            Label("Profile", systemImage: "person.crop.circle")
                        }
                        .tag(4)
                }
                .tint(.red)
            }
        }
    }
}
