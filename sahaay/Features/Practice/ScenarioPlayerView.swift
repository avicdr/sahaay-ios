//
//  ScenarioPlayerView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct ScenarioPlayerView: View {
    public let scenario: PracticeScenario
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentQuestionIndex: Int = 0
    @State private var selectedOptionIndex: Int? = nil
    @State private var isAnswerSubmitted: Bool = false
    @State private var correctAnswersCount: Int = 0
    @State private var isCompleted: Bool = false
    
    public init(scenario: PracticeScenario) {
        self.scenario = scenario
    }
    
    private var currentQuestion: PracticeScenario.ScenarioQuestion? {
        if currentQuestionIndex < scenario.questions.count {
            return scenario.questions[currentQuestionIndex]
        }
        return nil
    }
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if isCompleted {
                    completionView
                } else if let q = currentQuestion {
                    questionFlowView(q: q)
                }
            }
            .background(Color(.systemBackground))
            .navigationTitle(scenario.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Exit") { dismiss() }
                }
            }
        }
    }
    
    // MARK: - Question Flow
    private func questionFlowView(q: PracticeScenario.ScenarioQuestion) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Progress tracker
                HStack {
                    Text("DECISION \(currentQuestionIndex + 1) OF \(scenario.questions.count)")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(.red)
                    Spacer()
                }
                
                // Question text
                Text(q.prompt)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .lineSpacing(4)
                
                // Options
                VStack(spacing: 12) {
                    ForEach(Array(q.options.enumerated()), id: \.element.id) { index, option in
                        let isSelected = selectedOptionIndex == index
                        let isCorrect = index == q.correctIndex
                        
                        Button(action: {
                            guard !isAnswerSubmitted else { return }
                            HapticManager.shared.actionRequired()
                            selectedOptionIndex = index
                            isAnswerSubmitted = true
                            if isCorrect {
                                correctAnswersCount += 1
                                HapticManager.shared.confirmation()
                            }
                        }) {
                            HStack(alignment: .top, spacing: 14) {
                                Text(letterFor(index: index))
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                    .foregroundColor(buttonBadgeColor(isSelected: isSelected, isCorrect: isCorrect))
                                    .frame(width: 32, height: 32)
                                    .background(buttonBadgeBg(isSelected: isSelected, isCorrect: isCorrect))
                                    .clipShape(Circle())
                                
                                Text(option.text)
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)
                                
                                Spacer()
                                
                                if isAnswerSubmitted {
                                    if isCorrect {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                            .font(.system(size: 20))
                                    } else if isSelected {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.red)
                                            .font(.system(size: 20))
                                    }
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(buttonBackground(isSelected: isSelected, isCorrect: isCorrect))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(buttonBorder(isSelected: isSelected, isCorrect: isCorrect), lineWidth: 1.5)
                            )
                        }
                        .disabled(isAnswerSubmitted)
                    }
                }
                
                // Feedback Explanation Box
                if isAnswerSubmitted {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("FIRST AID RATIONALE")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundColor(.secondary)
                        
                        Text(q.explanation)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(.primary)
                            .lineSpacing(3)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    
                    // Next button
                    Button(action: {
                        advanceQuestion()
                    }) {
                        Text(currentQuestionIndex < scenario.questions.count - 1 ? "Next Decision" : "View Results")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.top, 8)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Completion View
    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 72))
                .foregroundColor(.green)
            
            VStack(spacing: 8) {
                Text("Scenario Mastered!")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                Text("You correctly made \(correctAnswersCount) of \(scenario.questions.count) life-saving decisions.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Text("+15% Sahaay Readiness Score Added")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.green)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.green.opacity(0.12))
                .clipShape(Capsule())
            
            Spacer()
            
            Button(action: {
                dismiss()
            }) {
                Text("Done")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }
    
    private func letterFor(index: Int) -> String {
        switch index {
        case 0: return "A"
        case 1: return "B"
        case 2: return "C"
        default: return "D"
        }
    }
    
    private func buttonBackground(isSelected: Bool, isCorrect: Bool) -> Color {
        guard isAnswerSubmitted else {
            return Color(.secondarySystemBackground)
        }
        if isCorrect {
            return Color.green.opacity(0.12)
        }
        if isSelected {
            return Color.red.opacity(0.12)
        }
        return Color(.secondarySystemBackground).opacity(0.5)
    }
    
    private func buttonBorder(isSelected: Bool, isCorrect: Bool) -> Color {
        guard isAnswerSubmitted else {
            return Color.clear
        }
        if isCorrect { return Color.green }
        if isSelected { return Color.red }
        return Color.clear
    }
    
    private func buttonBadgeColor(isSelected: Bool, isCorrect: Bool) -> Color {
        if isAnswerSubmitted {
            if isCorrect || isSelected { return .white }
        }
        return .primary
    }
    
    private func buttonBadgeBg(isSelected: Bool, isCorrect: Bool) -> Color {
        if isAnswerSubmitted {
            if isCorrect { return .green }
            if isSelected { return .red }
        }
        return Color(.tertiarySystemBackground)
    }
    
    private func advanceQuestion() {
        if currentQuestionIndex < scenario.questions.count - 1 {
            currentQuestionIndex += 1
            selectedOptionIndex = nil
            isAnswerSubmitted = false
        } else {
            ReadinessManager.shared.markPracticeCompleted(scenarioId: scenario.id)
            isCompleted = true
        }
    }
}
