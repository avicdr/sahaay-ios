//
//  EmergencyTimelineView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct EmergencyTimelineView: View {
    @ObservedObject var emergencyManager = EmergencyManager.shared
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Emergency Timeline")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Text("Live chronological log of all first-aid actions and alerts:")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                // Timeline Nodes
                if emergencyManager.timeline.isEmpty {
                    Text("No actions logged yet.")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(emergencyManager.timeline.enumerated()), id: \.element.id) { index, item in
                            HStack(alignment: .top, spacing: 16) {
                                // Time & Dot
                                VStack(spacing: 0) {
                                    Circle()
                                        .fill(item.isAlert ? Color.red : Color.accentColor)
                                        .frame(width: 14, height: 14)
                                    
                                    if index < emergencyManager.timeline.count - 1 {
                                        Rectangle()
                                            .fill(Color(.separator))
                                            .frame(width: 2)
                                            .frame(maxHeight: .infinity)
                                    }
                                }
                                .frame(width: 14)
                                
                                // Event Content
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(item.title)
                                            .font(.system(size: 15, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Text(item.timestamp, format: .dateTime.hour().minute().second())
                                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Text(item.detail)
                                        .font(.system(size: 13, weight: .regular, design: .rounded))
                                        .foregroundColor(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(.bottom, 24)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}
