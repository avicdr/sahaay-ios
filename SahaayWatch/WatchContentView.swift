import SwiftUI
import WatchKit

struct WatchContentView: View {
    @ObservedObject private var receiver = WatchSessionReceiver.shared
    @State private var holdProgress: CGFloat = 0
    @State private var holdingSOS = false
    @State private var holdTask: Task<Void, Never>?
    @State private var cprTask: Task<Void, Never>?
    @State private var isCPRPacing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if receiver.isEmergencyActive {
                    activeEmergency
                } else {
                    readyState
                }
                Text(receiver.isReachable ? "Connected" : "Will sync when connected")
                    .font(.footnote)
                    .foregroundStyle(receiver.isReachable ? .green : .secondary)
                Text(receiver.lastCommandStatus)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
        }
        .onDisappear { stopCPRPacing(); holdTask?.cancel() }
    }

    private var readyState: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().stroke(.red.opacity(0.3), lineWidth: 5)
                Circle().trim(from: 0, to: holdProgress).stroke(.red, style: .init(lineWidth: 5, lineCap: .round)).rotationEffect(.degrees(-90))
                Text("SOS").font(.title2.bold()).foregroundStyle(.white)
            }
            .frame(width: 92, height: 92)
            .background(.red, in: Circle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { _ in startSOSHold() }.onEnded { _ in cancelSOSHold() })
            Text(holdingSOS ? "Keep holding…" : "Hold for SOS").font(.footnote)
            Button("I'm Safe", systemImage: "checkmark.shield.fill") { receiver.requestSafetyCheckIn() }
                .tint(.green)
        }
    }

    private var activeEmergency: some View {
        VStack(spacing: 10) {
            Label("EMERGENCY", systemImage: "exclamationmark.octagon.fill").font(.footnote.bold()).foregroundStyle(.red)
            Text(receiver.currentStepTitle).font(.headline).multilineTextAlignment(.center)
            HStack {
                Button("Repeat", systemImage: "repeat") { receiver.requestRepeatStep() }
                Button("Next", systemImage: "arrow.right") { receiver.requestNextStep() }
            }
            Button(isCPRPacing ? "Stop CPR pace" : "CPR 110 BPM", systemImage: "heart.fill") { toggleCPRPacing() }
                .tint(isCPRPacing ? .orange : .red)
        }
    }

    private func startSOSHold() {
        guard !holdingSOS else { return }
        holdingSOS = true
        holdProgress = 0
        holdTask = Task { @MainActor in
            for tick in 1...12 {
                try? await Task.sleep(for: .milliseconds(100))
                guard !Task.isCancelled else { return }
                holdProgress = CGFloat(tick) / 12
            }
            holdingSOS = false
            holdProgress = 0
            WKInterfaceDevice.current().play(.notification)
            receiver.requestSOS()
        }
    }

    private func cancelSOSHold() {
        holdTask?.cancel()
        holdTask = nil
        holdingSOS = false
        holdProgress = 0
    }

    private func toggleCPRPacing() { isCPRPacing ? stopCPRPacing() : startCPRPacing() }
    private func startCPRPacing() {
        isCPRPacing = true
        cprTask = Task { @MainActor in
            while !Task.isCancelled {
                WKInterfaceDevice.current().play(.click)
                try? await Task.sleep(for: .milliseconds(545))
            }
        }
    }
    private func stopCPRPacing() { cprTask?.cancel(); cprTask = nil; isCPRPacing = false }
}
