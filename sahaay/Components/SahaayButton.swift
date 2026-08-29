//
//  SahaayButton.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public enum SahaayButtonStyle {
    case primary
    case secondary
    case destructive
    case outline
    case emergency
}

public struct SahaayButton: View {
    public let title: String
    public let systemImage: String?
    public let style: SahaayButtonStyle
    public let fullWidth: Bool
    public let action: () -> Void
    
    public init(
        _ title: String,
        systemImage: String? = nil,
        style: SahaayButtonStyle = .primary,
        fullWidth: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.fullWidth = fullWidth
        self.action = action
    }
    
    public var body: some View {
        Button(action: {
            HapticManager.shared.actionRequired()
            action()
        }) {
            HStack(spacing: 8) {
                if let systemImage = systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 17, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
            }
            .foregroundColor(foregroundColor)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(borderColor, lineWidth: style == .outline ? 1.5 : 0)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityLabel(Text(title))
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return Color.accentColor
        case .secondary:
            return Color(.secondarySystemBackground)
        case .destructive:
            return Color.red
        case .outline:
            return Color.clear
        case .emergency:
            return Color.red
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary:
            return .white
        case .secondary:
            return .primary
        case .destructive, .emergency:
            return .white
        case .outline:
            return .primary
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .outline:
            return Color(.separator)
        default:
            return Color.clear
        }
    }
}

public struct ScaleButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
