//
//  HistoryView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct HistoryView: View {
    @ObservedObject var historyStore = HistoryStore.shared
    
    @State private var selectedIncident: EmergencyIncident?
    @State private var showClearAllConfirmation: Bool = false
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            Group {
                if historyStore.incidents.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(historyStore.incidents) { incident in
                            Button(action: {
                                selectedIncident = incident
                            }) {
                                HStack(spacing: 16) {
                                    Image(systemName: incident.emergencyType.icon)
                                        .font(.system(size: 24))
                                        .foregroundColor(.red)
                                        .frame(width: 36)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(incident.emergencyType.title)
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)
                                        
                                        Text(incident.date.formatted(date: .abbreviated, time: .shortened))
                                            .font(.system(size: 13, weight: .regular, design: .rounded))
                                            .foregroundColor(.secondary)
                                        
                                        if let location = incident.locationDescription {
                                            Text(location)
                                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                                .foregroundColor(.secondary)
                                                .lineLimit(1)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: historyStore.deleteIncident)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Incident History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !historyStore.incidents.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear All") {
                            showClearAllConfirmation = true
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.red)
                    }
                }
            }
            .sheet(item: $selectedIncident) { incident in
                IncidentDetailSheet(incident: incident)
            }
            .confirmationDialog("Clear all incident history?", isPresented: $showClearAllConfirmation, titleVisibility: .visible) {
                Button("Delete All Incidents", role: .destructive) {
                    historyStore.clearAll()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This action cannot be undone. All saved incident logs will be permanently deleted.")
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 56))
                .foregroundColor(.secondary)
            
            Text("No Emergency Incidents")
                .font(.system(size: 20, weight: .bold, design: .rounded))
            
            Text("When you use Sahaay during an emergency, a private, secure record of your timeline and actions will be saved here.")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct IncidentDetailSheet: View {
    let incident: EmergencyIncident
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header card
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: incident.emergencyType.icon)
                                .foregroundColor(.red)
                                .font(.system(size: 24))
                            Text(incident.emergencyType.title)
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                        }
                        
                        Text(incident.date.formatted(date: .complete, time: .shortened))
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                        
                        let mins = Int(incident.durationSeconds) / 60
                        let secs = Int(incident.durationSeconds) % 60
                        Text("Duration: \(mins)m \(secs)s")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Location
                    if let location = incident.locationDescription {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("LOCATION")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundColor(.secondary)
                            Text(location)
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    
                    // Actions taken
                    VStack(alignment: .leading, spacing: 10) {
                        Text("ACTIONS LOGGED")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundColor(.secondary)
                        
                        ForEach(incident.actionsTaken, id: \.self) { action in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.system(size: 15))
                                Text(action)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Contacts notified
                    if !incident.contactsNotified.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("CONTACTS NOTIFIED")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundColor(.secondary)
                            Text(incident.contactsNotified.joined(separator: ", "))
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding()
            }
            .navigationTitle("Incident Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
