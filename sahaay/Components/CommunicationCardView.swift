//
//  CommunicationCardView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct CommunicationCard: Identifiable, Hashable {
    public var id: String
    public var title: String
    public var detail: String
    public var category: String
    public var icon: String
    
    public init(id: String = UUID().uuidString, title: String, detail: String, category: String, icon: String) {
        self.id = id
        self.title = title
        self.detail = detail
        self.category = category
        self.icon = icon
    }
}

public struct CommunicationCardView: View {
    @Environment(\.dismiss) private var dismiss
    
    public static let standardCards: [CommunicationCard] = [
        CommunicationCard(
            title: "I NEED EMERGENCY ASSISTANCE",
            detail: "Please call emergency services (112 / 911) immediately. I am unable to speak.",
            category: "Emergency",
            icon: "exclamationmark.octagon.fill"
        ),
        CommunicationCard(
            title: "I CANNOT SPEAK / DEAF",
            detail: "I have difficulty speaking. Please read this screen or write down messages for me.",
            category: "Accessibility",
            icon: "speaker.slash.fill"
        ),
        CommunicationCard(
            title: "MEDICAL EMERGENCY",
            detail: "Please check my Digital Emergency Card for medical info, blood type, and emergency contacts.",
            category: "Medical",
            icon: "cross.case.fill"
        ),
        CommunicationCard(
            title: "PLEASE STAY WITH ME",
            detail: "I feel unsafe or faint. Please do not leave me alone until help arrives.",
            category: "Safety",
            icon: "person.2.fill"
        ),
        CommunicationCard(
            title: "SEVERE ALLERGIC REACTION",
            detail: "I may need an Epinephrine Auto-Injector (EpiPen) or inhaler. Please check my bag.",
            category: "Allergy",
            icon: "allergens"
        )
    ]
    
    @State private var selectedCard: CommunicationCard = CommunicationCardView.standardCards[0]
    @State private var isFullScreenViewer: Bool = false
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Header Alert
                HStack(spacing: 12) {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.yellow)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("I CAN'T SPEAK MODE")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("Show these cards to bystanders or responders")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                }
                .padding(16)
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                
                // Cards Grid
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(Self.standardCards) { card in
                            Button(action: {
                                HapticManager.shared.actionRequired()
                                selectedCard = card
                                isFullScreenViewer = true
                            }) {
                                HStack(spacing: 16) {
                                    Image(systemName: card.icon)
                                        .font(.system(size: 28))
                                        .foregroundColor(.red)
                                        .frame(width: 44)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(card.title)
                                            .font(.system(size: 18, weight: .black, design: .rounded))
                                            .foregroundColor(.primary)
                                            .multilineTextAlignment(.leading)
                                        
                                        Text(card.detail)
                                            .font(.system(size: 14, weight: .regular, design: .rounded))
                                            .foregroundColor(.secondary)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.secondary)
                                }
                                .padding(18)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                            .buttonStyle(ScaleButtonStyle())
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
            .padding()
            .navigationTitle("Communication Cards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .bold))
                }
            }
            .fullScreenCover(isPresented: $isFullScreenViewer) {
                FullScreenCardDisplay(card: selectedCard)
            }
        }
    }
}

// Full screen bystander viewer
struct FullScreenCardDisplay: View {
    let card: CommunicationCard
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 32) {
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding()
                
                Spacer()
                
                Image(systemName: card.icon)
                    .font(.system(size: 80))
                    .foregroundColor(.yellow)
                
                Text(card.title)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Text(card.detail)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .lineSpacing(6)
                
                Spacer()
                
                Button(action: {
                    VoiceManager.shared.speak(card.title + ". " + card.detail)
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.3.fill")
                        Text("Speak Out Loud")
                    }
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 32)
                    .background(Color.yellow)
                    .clipShape(Capsule())
                }
                .padding(.bottom, 24)
            }
        }
    }
}
