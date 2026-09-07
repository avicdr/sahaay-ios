@testable import sahaay
import XCTest

@MainActor
final class EmergencySessionTests: XCTestCase {
    func testRestorationUsesLocalProtocolWhenArmingSessionHasNoResponse() {
        let store = InMemoryEmergencySessionStore()
        let metadata = EmergencySessionMetadata(activationSource: .watch)
        store.save(
            PersistedEmergencySession(
                state: .arming,
                metadata: metadata,
                emergencyType: .severeBleeding,
                isHelperMode: false,
                isCantSpeakMode: false,
                activeResponse: nil,
                currentStepIndex: 99,
                conversation: [],
                timeline: [],
                triageList: [],
                startTime: metadata.startedAt,
                location: EmergencyLocationSnapshot(),
                communicationState: .ready,
                guidanceState: .loading,
                watchSyncState: EmergencyWatchSyncState()
            )
        )

        let fixture = makeTestManager(store: store)

        XCTAssertEqual(fixture.manager.sessionState, .active)
        XCTAssertEqual(fixture.manager.emergencyType, .severeBleeding)
        XCTAssertNotNil(fixture.manager.activeResponse)
        XCTAssertLessThan(fixture.manager.currentStepIndex, fixture.manager.activeResponse?.steps.count ?? 0)
        XCTAssertEqual(fixture.manager.guidanceState, .fallback)
        XCTAssertEqual(fixture.manager.guidanceSource, .local)
    }

    func testFailingAIContinuesWithOfflineProtocol() async {
        let fixture = makeTestManager(
            aiService: FailingAIService(),
            aiConfiguration: FixedAIConfiguration(isAIConfigured: true)
        )
        fixture.manager.startEmergency(type: .fire)
        await Task.yield()

        XCTAssertEqual(fixture.manager.sessionState, .active)
        XCTAssertEqual(fixture.manager.guidanceState, .fallback)
        XCTAssertTrue(fixture.manager.isAIServiceUnavailable)
        XCTAssertEqual(fixture.manager.activeResponse?.steps.first?.title, OfflineProtocols.protocolFor(emergencyType: .fire).steps.first?.title)
    }
}
