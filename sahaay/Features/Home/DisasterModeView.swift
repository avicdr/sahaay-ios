//
//  DisasterModeView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct DisasterCategory: Identifiable {
    public var id: String
    public var title: String
    public var icon: String
    public var immediateSteps: [String]
    public var warnings: [String]
}

public struct DisasterModeView: View {
    @Environment(\.dismiss) private var dismiss
    
    private let disasters: [DisasterCategory] = [
        DisasterCategory(
            id: "earthquake",
            title: "Earthquake",
            icon: "waveform.path",
            immediateSteps: [
                "DROP onto your hands and knees.",
                "COVER your head and neck under a sturdy table or desk.",
                "HOLD ON until shaking stops completely.",
                "If outdoors, move to a clear area away from buildings and power lines."
            ],
            warnings: [
                "Do NOT use elevators.",
                "Do NOT run outside while shaking is occurring (falling debris danger)."
            ]
        ),
        DisasterCategory(
            id: "flood",
            title: "Flood / Inundation",
            icon: "water.waves",
            immediateSteps: [
                "Move immediately to higher ground or upper floors.",
                "Turn off main electricity and gas switches before water reaches appliances.",
                "Keep emergency go-bag and clean drinking water within reach."
            ],
            warnings: [
                "Never walk, swim, or drive through moving floodwaters (Turn Around, Don't Drown).",
                "Stay clear of downed power cables in standing water."
            ]
        ),
        DisasterCategory(
            id: "storm",
            title: "Cyclone / Severe Storm",
            icon: "tornado",
            immediateSteps: [
                "Stay indoors in an interior windowless room.",
                "Keep battery-powered radio or offline phone alerts on.",
                "Store ample tap water for drinking and sanitation."
            ],
            warnings: [
                "Beware the calm 'Eye of the Storm'—fierce reverse winds will resume abruptly."
            ]
        ),
        DisasterCategory(
            id: "heat",
            title: "Extreme Heatwave",
            icon: "sun.max.trianglebadge.exclamationmark.fill",
            immediateSteps: [
                "Drink water regularly even if not thirsty.",
                "Stay in the coolest room or public cooling shelter.",
                "Wipe skin with cool damp towels."
            ],
            warnings: [
                "Never leave children or pets in parked vehicles for even 1 minute."
            ]
        )
    ]
    
    @State private var selectedDisasterId: String = "earthquake"
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header Alert Banner
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.shield.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("DISASTER PREPAREDNESS")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                            Text("Offline survival protocols for large-scale crises")
                                .font(.system(size: 13, weight: .regular, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Disaster Selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(disasters) { d in
                                Button(action: {
                                    HapticManager.shared.actionRequired()
                                    selectedDisasterId = d.id
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: d.icon)
                                        Text(d.title)
                                    }
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(selectedDisasterId == d.id ? .white : .primary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(selectedDisasterId == d.id ? Color.orange : Color(.secondarySystemBackground))
                                    .clipShape(Capsule())
                                }
                            }
                        }
                    }
                    
                    if let active = disasters.first(where: { $0.id == selectedDisasterId }) {
                        VStack(alignment: .leading, spacing: 18) {
                            Text("Immediate Actions: \(active.title)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                            
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(Array(active.immediateSteps.enumerated()), id: \.offset) { index, step in
                                    HStack(alignment: .top, spacing: 12) {
                                        Text("\(index + 1)")
                                            .font(.system(size: 14, weight: .black, design: .rounded))
                                            .foregroundColor(.white)
                                            .frame(width: 24, height: 24)
                                            .background(Color.orange)
                                            .clipShape(Circle())
                                        
                                        Text(step)
                                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                                            .foregroundColor(.primary)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                            
                            // Critical Warnings
                            VStack(alignment: .leading, spacing: 8) {
                                Text("CRITICAL SAFETY WARNINGS")
                                    .font(.system(size: 12, weight: .black, design: .rounded))
                                    .foregroundColor(.red)
                                
                                ForEach(active.warnings, id: \.self) { warning in
                                    HStack(alignment: .top, spacing: 8) {
                                        Image(systemName: "xmark.octagon.fill")
                                            .foregroundColor(.red)
                                            .font(.system(size: 14))
                                        Text(warning)
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                    }
                                }
                            }
                            .padding(14)
                            .background(Color.red.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    
                    // Offline Go-Bag Checklist
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ESSENTIAL EMERGENCY GO-BAG")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(.secondary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            checklistRow(title: "Bottled water (3L per person)", icon: "waterbottle.fill")
                            checklistRow(title: "LED Torch + Spare Batteries", icon: "flashlight.on.fill")
                            checklistRow(title: "First-aid kit & Essential Meds", icon: "cross.case.fill")
                            checklistRow(title: "Whistle (to signal rescue teams)", icon: "waveform")
                            checklistRow(title: "Charged 20,000mAh Power Bank", icon: "battery.100.bolt")
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding()
            }
            .navigationTitle("Disaster Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func checklistRow(title: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 24)
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.system(size: 16))
        }
    }
}
