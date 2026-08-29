//
//  CallScriptSheet.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct CallScriptSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    @ObservedObject var locationManager = LocationManager.shared
    @ObservedObject var emergencyManager = EmergencyManager.shared
    
    @State private var isCopied: Bool = false
    @State private var showConfirmCall: Bool = false
    @State private var selectedEmergencyNumber: String = "112"
    @State private var isFullScreenTeleprompter: Bool = false
    
    public init() {}
    
    private var scriptItems: [(number: Int, label: String, content: String, icon: String)] {
        let isConscious = emergencyManager.emergencyType != .unconscious
        let isBreathing = emergencyManager.emergencyType != .choking && emergencyManager.emergencyType != .unconscious
        let hasBleeding = emergencyManager.emergencyType == .severeBleeding
        
        return [
            (1, "WHERE YOU ARE", locationManager.emergencyLocationDescription, "location.fill"),
            (2, "WHAT HAPPENED", emergencyManager.emergencyType.title, "exclamationmark.triangle.fill"),
            (3, "PEOPLE INVOLVED", emergencyManager.isHelperMode ? "\(max(1, emergencyManager.triageList.count)) person(s)" : "1 person", "person.2.fill"),
            (4, "CONSCIOUSNESS", isConscious ? "Conscious & responsive" : "UNCONSCIOUS / UNRESPONSIVE", "eye.fill"),
            (5, "BREATHING", isBreathing ? "Breathing currently" : "NOT BREATHING / STRUGGLING", "wind"),
            (6, "BLEEDING", hasBleeding ? "SEVERE ACTIVE BLEEDING" : "No catastrophic bleeding", "drop.fill")
        ]
    }
    
    private var fullScriptText: String {
        scriptItems.map { "\($0.number). \($0.label): \($0.content)" }.joined(separator: "\n")
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Call banner
                    VStack(spacing: 12) {
                        Image(systemName: "phone.circle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.red)
                        
                        Text("Emergency Call Assistance")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                        
                        Text("Read this script when the dispatcher answers:")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    HStack(spacing: 8) {
                        Image(systemName: locationManager.isLocationFresh ? "location.fill" : "location.slash")
                        VStack(alignment: .leading, spacing: 2) {
                            Text(locationManager.locationStatusText)
                            Text(locationManager.locationDetailText)
                                .font(.caption)
                        }
                    }
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(locationManager.isLocationFresh ? .green : .orange)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background((locationManager.isLocationFresh ? Color.green : Color.orange).opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    
                    // Script Cards
                    VStack(spacing: 12) {
                        ForEach(scriptItems, id: \.number) { item in
                            HStack(alignment: .top, spacing: 14) {
                                Text("\(item.number)")
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(width: 28, height: 28)
                                    .background(Color.red)
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.label)
                                        .font(.system(size: 12, weight: .black, design: .rounded))
                                        .foregroundColor(.secondary)
                                        .tracking(0.5)
                                    
                                    Text(item.content)
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(.primary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                
                                Spacer()
                                
                                Image(systemName: item.icon)
                                    .foregroundColor(.secondary.opacity(0.6))
                                    .font(.system(size: 16))
                            }
                            .padding(14)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                    
                    // Utilities: Copy & Teleprompter
                    HStack(spacing: 12) {
                        Button(action: {
                            UIPasteboard.general.string = fullScriptText
                            HapticManager.shared.actionRequired()
                            isCopied = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                isCopied = false
                            }
                        }) {
                            HStack {
                                Image(systemName: isCopied ? "checkmark" : "doc.on.doc.fill")
                                Text(isCopied ? "Copied" : "Copy Script")
                            }
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.tertiarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        
                        Button(action: {
                            isFullScreenTeleprompter = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                Text("Teleprompter")
                            }
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.tertiarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    
                    // Primary Direct Call Button
                    Button(action: {
                        showConfirmCall = true
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: "phone.fill")
                                .font(.system(size: 20, weight: .bold))
                            Text("CALL EMERGENCY SERVICES (\(EmergencyCallService.shared.currentRegion.primaryNumber))")
                                .font(.system(size: 17, weight: .black, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.red)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: Color.red.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .padding(.top, 8)
                }
                .padding()
            }
            .navigationTitle("Call Script")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .bold))
                }
            }
            .confirmationDialog(
                "You're about to call emergency services.",
                isPresented: $showConfirmCall,
                titleVisibility: .visible
            ) {
                let region = EmergencyCallService.shared.currentRegion
                ForEach(region.numbers) { item in
                    Button("\(item.title) (\(item.number))") {
                        EmergencyCallService.shared.dial(number: item.number)
                        emergencyManager.addTimelineEvent(title: "Emergency Call Initiated", detail: "Opened the device call flow for \(item.title) (\(item.number)).", icon: "phone.fill")
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This opens your device’s emergency call flow. Confirm your location with the dispatcher, especially if it is unavailable or stale.")
            }
            .fullScreenCover(isPresented: $isFullScreenTeleprompter) {
                FullScreenTeleprompterView(scriptItems: scriptItems)
            }
        }
    }
}

struct FullScreenTeleprompterView: View {
    let scriptItems: [(number: Int, label: String, content: String, icon: String)]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    Text("DISPATCHER TELEPROMPTER")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.red)
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal)
                .padding(.top, 16)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(scriptItems, id: \.number) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(item.number). \(item.label)")
                                    .font(.system(size: 14, weight: .black, design: .rounded))
                                    .foregroundColor(.yellow)
                                
                                Text(item.content)
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                    .padding()
                }
            }
        }
    }
}
