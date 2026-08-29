import Foundation
import Combine

@MainActor
public final class AccessibilitySettings: ObservableObject {
    public static let shared = AccessibilitySettings()

    private enum Key {
        static let largeEmergencyControls = "SAHAAY_LARGE_EMERGENCY_CONTROLS"
        static let highContrastEmergencyMode = "SAHAAY_HIGH_CONTRAST_EMERGENCY_MODE"
    }

    @Published public var largeEmergencyControls: Bool {
        didSet { UserDefaults.standard.set(largeEmergencyControls, forKey: Key.largeEmergencyControls) }
    }
    @Published public var highContrastEmergencyMode: Bool {
        didSet { UserDefaults.standard.set(highContrastEmergencyMode, forKey: Key.highContrastEmergencyMode) }
    }

    private init() {
        largeEmergencyControls = UserDefaults.standard.bool(forKey: Key.largeEmergencyControls)
        highContrastEmergencyMode = UserDefaults.standard.bool(forKey: Key.highContrastEmergencyMode)
    }
}
