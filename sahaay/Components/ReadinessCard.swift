//
//  ReadinessCard.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct ReadinessCard: View {
    public let score: Int
    public let items: [ReadinessItem]
    public let onSelectPractice: () -> Void
    public let onSelectProfile: () -> Void
    
    public init(
        score: Int,
        items: [ReadinessItem],
        onSelectPractice: @escaping () -> Void,
        onSelectProfile: @escaping () -> Void
    ) {
        self.score = score
        self.items = items
        self.onSelectPractice = onSelectPractice
        self.onSelectProfile = onSelectProfile
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with circular indicator
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(Color.accentColor.opacity(0.2), lineWidth: 6)
                        .frame(width: 58, height: 58)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(score) / 100.0)
                        .stroke(
                            LinearGradient(
                                colors: score > 70 ? [.green, .teal] : [.orange, .yellow],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 58, height: 58)
                    
                    Text("\(score)%")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.primary)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    Text("Sahaay Preparedness")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(score >= 80 ? "Fully prepared for unexpected emergencies" : "Complete remaining items to boost readiness")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Divider()
            
            // Checklist Items
            VStack(alignment: .leading, spacing: 10) {
                ForEach(items) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.isComplete ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(item.isComplete ? .green : .secondary)
                        
                        VStack(alignment: .leading, spacing: 1) {
                            Text(item.title)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.primary)
                            Text(item.detail)
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        if !item.isComplete {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if item.id == "practice" {
                            onSelectPractice()
                        } else if item.id == "profile" || item.id == "contacts" {
                            onSelectProfile()
                        }
                    }
                }
            }
        }
        .padding(18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
