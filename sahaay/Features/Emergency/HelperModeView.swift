//
//  HelperModeView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct HelperModeView: View {
    @ObservedObject var emergencyManager = EmergencyManager.shared
    
    @State private var showingAddPersonSheet: Bool = false
    @State private var newPersonLabel: String = "Person"
    @State private var newPersonCondition: String = "Injured"
    @State private var newPersonIsConscious: Bool = true
    @State private var newPersonIsBreathing: Bool = true
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "person.3.sequence.fill")
                            .foregroundColor(.orange)
                        Text("HELPER MODE / INCIDENT TRIAGE")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    
                    Text("Multi-Person Organization")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    
                    Text("Keep track of victims to report accurately to incoming paramedics:")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                // Victim List
                VStack(spacing: 12) {
                    ForEach(emergencyManager.triageList) { person in
                        triagePersonCard(person: person)
                    }
                }
                .padding(.horizontal)
                
                // Add Person Button
                Button(action: {
                    HapticManager.shared.actionRequired()
                    newPersonLabel = "Person \(emergencyManager.triageList.count + 1)"
                    showingAddPersonSheet = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Another Person / Victim")
                    }
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal)
                
                // Helper Best Practices Box
                VStack(alignment: .leading, spacing: 8) {
                    Text("HELPER PRINCIPLES")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(.secondary)
                    
                    Text("• Stay calm and speak in a clear, reassuring voice.")
                        .font(.system(size: 14, design: .rounded))
                    Text("• Delegate tasks: 'You in the blue shirt, call 112 now!'")
                        .font(.system(size: 14, design: .rounded))
                    Text("• Prioritize unresponsive & non-breathing individuals first.")
                        .font(.system(size: 14, design: .rounded))
                }
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal)
                
                Spacer(minLength: 24)
            }
        }
        .sheet(isPresented: $showingAddPersonSheet) {
            NavigationStack {
                Form {
                    Section("Person Label") {
                        TextField("e.g., Person 2 (Driver)", text: $newPersonLabel)
                    }
                    Section("Status & Condition") {
                        TextField("e.g., Leg fracture, dazed", text: $newPersonCondition)
                        Toggle("Is Conscious", isOn: $newPersonIsConscious)
                        Toggle("Is Breathing", isOn: $newPersonIsBreathing)
                    }
                }
                .navigationTitle("Add Victim / Person")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showingAddPersonSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            let person = TriagePerson(
                                label: newPersonLabel,
                                condition: newPersonCondition,
                                isConscious: newPersonIsConscious,
                                isBreathing: newPersonIsBreathing
                            )
                            emergencyManager.triageList.append(person)
                            emergencyManager.addTimelineEvent(title: "Added to Triage: \(person.label)", detail: "\(person.condition) (Conscious: \(person.isConscious))", icon: "person.badge.plus")
                            showingAddPersonSheet = false
                        }
                    }
                }
            }
        }
    }
    
    private func triagePersonCard(person: TriagePerson) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(person.label)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Spacer()
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(person.isConscious ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    Text(person.isConscious ? "Conscious" : "Unconscious")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(person.isConscious ? .green : .red)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background((person.isConscious ? Color.green : Color.red).opacity(0.12))
                .clipShape(Capsule())
            }
            
            Text(person.condition)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                Label(person.isBreathing ? "Breathing" : "No Breathing", systemImage: "wind")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(person.isBreathing ? .primary : .red)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
