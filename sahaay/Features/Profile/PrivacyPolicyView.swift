//
//  PrivacyPolicyView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.accentColor)
                        
                        Text("Privacy as a Core Principle")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                        
                        Text("Sahaay is designed to protect your life without compromising your privacy.")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // On-Device Guarantee
                    privacySection(
                        title: "1. What Stays on Your Device",
                        icon: "iphone.gen3",
                        color: .green,
                        points: [
                            "Your full Medical Profile, blood group, and emergency notes are stored strictly in local on-device sandbox storage.",
                            "Your Trusted Circle contact list and personal phone numbers never leave your iPhone.",
                            "Emergency incident timeline logs and past history are private to your device.",
                            "No third-party analytics, ads, or tracking SDKs are included."
                        ]
                    )
                    
                    // Groq AI Transmission
                    privacySection(
                        title: "2. What is Sent to Groq AI",
                        icon: "sparkles",
                        color: .blue,
                        points: [
                            "Only a minimal, anonymized context payload containing the immediate situation description is transmitted for step-by-step guidance generation.",
                            "We NEVER send your contact list, phone numbers, full location coordinates, private photos, or unrelated health records to Groq.",
                            "If network is disconnected or no API key is set, Sahaay runs 100% locally using built-in deterministic first-aid protocols."
                        ]
                    )
                    
                    // Permissions
                    privacySection(
                        title: "3. Device Permissions & Transparency",
                        icon: "hand.raised.fill",
                        color: .orange,
                        points: [
                            "Location: Used solely during active emergency mode to share coordinates with first responders and calculate nearest emergency rooms.",
                            "Microphone & Speech: Used only during emergency hands-free voice guidance when you speak commands.",
                            "Notifications: Used only for emergency-related alerts that you explicitly enable."
                        ]
                    )
                }
                .padding()
            }
            .navigationTitle("Privacy & Safety")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func privacySection(title: String, icon: String, color: Color, points: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 20))
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(points, id: \.self) { pt in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(color)
                        Text(pt)
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundColor(.primary)
                            .lineSpacing(2)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
