//
//  MessageComposer.swift
//  sahaay
//

import MessageUI
import SwiftUI

public struct MessageDraft: Identifiable {
    public let id = UUID()
    public let recipients: [String]
    public let body: String

    public init(recipients: [String], body: String) {
        self.recipients = recipients
        self.body = body
    }
}

public struct MessageComposer: UIViewControllerRepresentable {
    public let draft: MessageDraft
    public let onCompletion: (MessageComposeResult) -> Void

    public init(draft: MessageDraft, onCompletion: @escaping (MessageComposeResult) -> Void) {
        self.draft = draft
        self.onCompletion = onCompletion
    }

    public static var canSendText: Bool { MFMessageComposeViewController.canSendText() }

    public func makeCoordinator() -> Coordinator { Coordinator(onCompletion: onCompletion) }

    public func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controller = MFMessageComposeViewController()
        controller.messageComposeDelegate = context.coordinator
        controller.recipients = draft.recipients
        controller.body = draft.body
        return controller
    }

    public func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}

    public final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        private let onCompletion: (MessageComposeResult) -> Void

        init(onCompletion: @escaping (MessageComposeResult) -> Void) {
            self.onCompletion = onCompletion
        }

        public func messageComposeViewController(
            _ controller: MFMessageComposeViewController,
            didFinishWith result: MessageComposeResult
        ) {
            controller.dismiss(animated: true) { self.onCompletion(result) }
        }
    }
}
