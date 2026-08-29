//
//  PracticeListView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct PracticeScenario: Identifiable, Hashable {
    public var id: String
    public var title: String
    public var subtitle: String
    public var durationMinutes: Int
    public var category: EmergencyType
    public var questions: [ScenarioQuestion]
    
    public struct ScenarioQuestion: Identifiable, Hashable {
        public var id: String
        public var prompt: String
        public var options: [Option]
        public var correctIndex: Int
        public var explanation: String
        
        public struct Option: Identifiable, Hashable {
            public var id: String
            public var text: String
        }
    }
}

public final class PracticeData {
    public static let scenarios: [PracticeScenario] = [
        PracticeScenario(
            id: "scen-collapse",
            title: "Someone Suddenly Collapses",
            subtitle: "Unresponsive adult in an office lobby",
            durationMinutes: 2,
            category: .unconscious,
            questions: [
                PracticeScenario.ScenarioQuestion(
                    id: "q1",
                    prompt: "A colleague collapses to the floor and is not moving. What is your FIRST action?",
                    options: [
                        .init(id: "o1", text: "Give them a glass of water immediately"),
                        .init(id: "o2", text: "Check responsiveness: Tap shoulders and shout 'Are you okay?'"),
                        .init(id: "o3", text: "Slap their face to wake them up")
                    ],
                    correctIndex: 1,
                    explanation: "Always check for responsiveness first. Giving water to an unresponsive person causes fatal lung aspiration."
                ),
                PracticeScenario.ScenarioQuestion(
                    id: "q2",
                    prompt: "The person is unresponsive and only making occasional gasping sounds. What do you do?",
                    options: [
                        .init(id: "o1", text: "Assume they are sleeping and leave them alone"),
                        .init(id: "o2", text: "Call 112, place hands in chest center, and start CPR compressions"),
                        .init(id: "o3", text: "Put a pillow under their head")
                    ],
                    correctIndex: 1,
                    explanation: "Agonal gasping is NOT normal breathing—it is a sign of cardiac arrest requiring immediate CPR."
                )
            ]
        ),
        PracticeScenario(
            id: "scen-choking",
            title: "Friend is Choking at Dinner",
            subtitle: "Foreign object lodged in airway",
            durationMinutes: 2,
            category: .choking,
            questions: [
                PracticeScenario.ScenarioQuestion(
                    id: "q1",
                    prompt: "Your friend stands up clutching their throat and cannot speak or cough. What should you do first?",
                    options: [
                        .init(id: "o1", text: "Deliver 5 firm back blows between their shoulder blades"),
                        .init(id: "o2", text: "Tell them to swallow bread or water"),
                        .init(id: "o3", text: "Blindly stick your fingers deep into their throat")
                    ],
                    correctIndex: 0,
                    explanation: "Lean them forward and give 5 firm back blows. Blind finger sweeps can push the object deeper."
                ),
                PracticeScenario.ScenarioQuestion(
                    id: "q2",
                    prompt: "Back blows didn't clear the obstruction. What is the next technique?",
                    options: [
                        .init(id: "o1", text: "Perform 5 abdominal thrusts (Heimlich maneuver) just above the navel"),
                        .init(id: "o2", text: "Hang them upside down"),
                        .init(id: "o3", text: "Wait 10 minutes to see if it dissolves")
                    ],
                    correctIndex: 0,
                    explanation: "Alternate between 5 back blows and 5 inward-and-upward abdominal thrusts until clear."
                )
            ]
        ),
        PracticeScenario(
            id: "scen-bleeding",
            title: "Severe Bleeding From Deep Cut",
            subtitle: "Workshop accident with heavy blood flow",
            durationMinutes: 2,
            category: .severeBleeding,
            questions: [
                PracticeScenario.ScenarioQuestion(
                    id: "q1",
                    prompt: "Blood is spurting heavily from a deep laceration on the forearm. What is the most effective initial action?",
                    options: [
                        .init(id: "o1", text: "Apply direct, firm, continuous pressure with a clean cloth"),
                        .init(id: "o2", text: "Wash the wound with hot water"),
                        .init(id: "o3", text: "Apply butter and powder to dry the blood")
                    ],
                    correctIndex: 0,
                    explanation: "Direct uninterrupted pressure physically occludes ruptured blood vessels."
                )
            ]
        ),
        PracticeScenario(
            id: "scen-burn",
            title: "Hot Water Scald Burn",
            subtitle: "Kitchen cooking accident",
            durationMinutes: 2,
            category: .burn,
            questions: [
                PracticeScenario.ScenarioQuestion(
                    id: "q1",
                    prompt: "Boiling water spills across a person's hand. What is the correct first-aid step?",
                    options: [
                        .init(id: "o1", text: "Hold under cool, running tap water for 10–20 minutes"),
                        .init(id: "o2", text: "Apply ice cubes directly on the burn"),
                        .init(id: "o3", text: "Apply toothpaste or butter")
                    ],
                    correctIndex: 0,
                    explanation: "Cool running water safely draws heat out of skin tissue. Ice causes cold-induced tissue necrosis."
                )
            ]
        )
    ]
}

public struct PracticeListView: View {
    @ObservedObject var readinessManager = ReadinessManager.shared
    @State private var selectedScenario: PracticeScenario?
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header Banner
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Practice Mode")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                        Text("Interactive emergency simulations. Train your reflexes so you stay calm under pressure.")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    // Scenarios List
                    VStack(spacing: 14) {
                        ForEach(PracticeData.scenarios) { scenario in
                            let isCompleted = readinessManager.completedPracticeScenarios.contains(scenario.id)
                            
                            Button(action: {
                                HapticManager.shared.actionRequired()
                                selectedScenario = scenario
                            }) {
                                HStack(spacing: 16) {
                                    Image(systemName: scenario.category.icon)
                                        .font(.system(size: 26))
                                        .foregroundColor(isCompleted ? .green : .red)
                                        .frame(width: 44)
                                    
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack {
                                            Text(scenario.title)
                                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                                .foregroundColor(.primary)
                                            Spacer()
                                            if isCompleted {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(.green)
                                            }
                                        }
                                        
                                        Text(scenario.subtitle)
                                            .font(.system(size: 13, weight: .regular, design: .rounded))
                                            .foregroundColor(.secondary)
                                        
                                        Text("⏱ ~\(scenario.durationMinutes) min simulation")
                                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                                            .foregroundColor(.secondary.opacity(0.8))
                                            .padding(.top, 2)
                                    }
                                }
                                .padding(16)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                            .buttonStyle(ScaleButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Practice")
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(item: $selectedScenario) { scenario in
                ScenarioPlayerView(scenario: scenario)
            }
        }
    }
}
