//
//  SafeWalkView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct SafeWalkView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var emergencyManager = EmergencyManager.shared
    @ObservedObject var locationManager = LocationManager.shared
    
    @State private var destinationName: String = "Home"
    @State private var estimatedMinutes: Int = 15
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if emergencyManager.isSafeWalkActive {
                        activeSafeWalkView
                    } else {
                        setupSafeWalkView
                    }
                }
                .padding()
            }
            .navigationTitle("Safe Walk")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
    
    // MARK: - Setup Safe Walk
    private var setupSafeWalkView: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "figure.walk.motion")
                        .font(.system(size: 28))
                        .foregroundColor(.accentColor)
                    Text("Safe Walk Companion")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                }
                
                Text("Going on a late-night walk or solo commute? Set an estimated arrival time. Sahaay will check in on you if you don't arrive on schedule.")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            // Destination picker
            VStack(alignment: .leading, spacing: 10) {
                Text("DESTINATION")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundColor(.secondary)
                
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundColor(.red)
                    TextField("Destination (e.g. Home, Hostel, Metro)", text: $destinationName)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                }
                .padding(14)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            
            // Estimated time selector
            VStack(alignment: .leading, spacing: 10) {
                Text("ESTIMATED JOURNEY TIME")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundColor(.secondary)
                
                HStack(spacing: 10) {
                    ForEach([10, 15, 20, 30], id: \.self) { mins in
                        Button(action: {
                            HapticManager.shared.actionRequired()
                            estimatedMinutes = mins
                        }) {
                            Text("\(mins) min")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(estimatedMinutes == mins ? .white : .primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(estimatedMinutes == mins ? Color.accentColor : Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
            }
            
            // Start button
            Button(action: {
                emergencyManager.startSafeWalk(destination: destinationName, minutes: estimatedMinutes)
            }) {
                HStack {
                    Image(systemName: "figure.walk")
                    Text("START SAFE WALK")
                }
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Color.accentColor)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(.top, 10)
            
            Text("Disclaimer: Safe Walk is a timer-based accompaniment tool and does not guarantee personal safety or replace law enforcement.")
                .font(.system(size: 11, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }
    
    // MARK: - Active Safe Walk View
    private var activeSafeWalkView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .stroke(Color.accentColor.opacity(0.15), lineWidth: 12)
                    .frame(width: 200, height: 200)
                
                VStack(spacing: 4) {
                    Image(systemName: "figure.walk")
                        .font(.system(size: 32))
                        .foregroundColor(.accentColor)
                    
                    let mins = emergencyManager.safeWalkRemainingSeconds / 60
                    let secs = emergencyManager.safeWalkRemainingSeconds % 60
                    Text(String(format: "%02d:%02d", mins, secs))
                        .font(.system(size: 40, weight: .black, design: .monospaced))
                        .foregroundColor(.primary)
                    
                    Text("Destination: \(emergencyManager.safeWalkDestination)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.top, 16)
            
            if emergencyManager.showSafeWalkCheckInAlert {
                VStack(spacing: 12) {
                    Text("⚠️ ARE YOU OKAY?")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.red)
                    Text("Your expected arrival time was reached. Please confirm you are safe, or Sahaay will offer emergency contact escalation.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .background(Color.red.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            
            VStack(spacing: 12) {
                Button(action: {
                    emergencyManager.endSafeWalk(arrivedSafely: true)
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                        Text("I HAVE ARRIVED SAFELY")
                    }
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.green)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                
                Button(action: {
                    emergencyManager.endSafeWalk(arrivedSafely: false)
                    emergencyManager.startEmergency(type: .unsafeSituation, initialDescription: "Safe Walk escalation: User requested emergency help")
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "exclamationmark.octagon.fill")
                        Text("I NEED HELP (START SOS)")
                    }
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.red.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }
}
