@testable import sahaay
import XCTest

final class ProtocolEngineTests: XCTestCase {
    func testEveryScenarioHasCompleteOrderedLocalProtocol() {
        let engine = OfflineProtocolEngine()

        for scenario in EmergencyType.allCases {
            let localProtocol = engine.makeProtocol(for: scenario)
            XCTAssertEqual(localProtocol.scenario, scenario)
            XCTAssertEqual(localProtocol.title, scenario.title)
            XCTAssertFalse(localProtocol.initialAction.isEmpty, "\(scenario) needs an immediate action")
            XCTAssertFalse(localProtocol.steps.isEmpty, "\(scenario) needs at least one step")
            XCTAssertEqual(localProtocol.steps.map(\.order), Array(1...localProtocol.steps.count), "\(scenario) steps must be ordered")
            XCTAssertFalse(localProtocol.warnings.isEmpty, "\(scenario) needs a safety warning")
            XCTAssertFalse(localProtocol.completionCriteria.isEmpty, "\(scenario) needs completion criteria")
            XCTAssertFalse(localProtocol.escalationGuidance.isEmpty, "\(scenario) needs escalation guidance")
            XCTAssertTrue(localProtocol.recommendsEmergencyServices || localProtocol.response.shouldNotifyTrustedContacts)
            XCTAssertTrue(localProtocol.supportsCantSpeak)
        }
    }

    func testHelperModeProducesAProtocolForEveryScenario() {
        for scenario in EmergencyType.allCases {
            XCTAssertFalse(OfflineProtocols.protocolFor(emergencyType: scenario, helperMode: true).steps.isEmpty)
        }
    }
}
