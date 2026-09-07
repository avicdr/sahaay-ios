@testable import sahaay
import XCTest

@MainActor
final class EmergencyManagerTests: XCTestCase {
    func testStartTransitionsFromArmingToActiveAndPersistsSession() async {
        let fixture = makeTestManager()

        fixture.manager.startEmergency(type: .choking, source: .sosHold)
        await Task.yield()

        XCTAssertEqual(fixture.manager.sessionState, .active)
        XCTAssertEqual(fixture.manager.emergencyType, .choking)
        XCTAssertEqual(fixture.manager.sessionMetadata?.activationSource, .sosHold)
        XCTAssertEqual(fixture.store.session?.state, .active)
        XCTAssertEqual(fixture.store.session?.currentStepIndex, 0)
        XCTAssertEqual(fixture.watch.updates.last?.isActive, true)
    }

    func testDuplicateSOSDoesNotReplaceAnInProgressSession() async {
        let fixture = makeTestManager()
        fixture.manager.startEmergency(type: .choking)
        await Task.yield()
        let originalID = fixture.manager.sessionMetadata?.id

        fixture.manager.startEmergency(type: .burn, source: .watch)

        XCTAssertEqual(fixture.manager.sessionMetadata?.id, originalID)
        XCTAssertEqual(fixture.manager.emergencyType, .choking)
        XCTAssertEqual(fixture.manager.sessionState, .active)
    }

    func testPauseResumePreservesCurrentStep() async {
        let fixture = makeTestManager()
        fixture.manager.startEmergency(type: .unconscious)
        await Task.yield()
        fixture.manager.nextStep()

        fixture.manager.pauseEmergency()
        XCTAssertEqual(fixture.manager.sessionState, .paused)
        XCTAssertEqual(fixture.manager.currentStepIndex, 1)
        XCTAssertEqual(fixture.store.session?.state, .paused)

        fixture.manager.resumeEmergency()
        XCTAssertEqual(fixture.manager.sessionState, .active)
        XCTAssertEqual(fixture.manager.currentStepIndex, 1)
    }

    func testCancellationRejectsLateAIResponseAndDoesNotWriteHistory() async {
        let ai = ControlledAIService()
        let fixture = makeTestManager(aiService: ai)
        fixture.manager.startEmergency(type: .unconscious)
        await Task.yield()

        fixture.manager.cancelEmergency()
        ai.complete()
        await Task.yield()

        XCTAssertEqual(fixture.manager.sessionState, .cancelled)
        XCTAssertNil(fixture.manager.activeResponse)
        XCTAssertNil(fixture.store.session)
        XCTAssertTrue(fixture.history.incidents.isEmpty)
    }

    func testResolutionIsIdempotentAndWritesOneHistoryEntry() async {
        let fixture = makeTestManager()
        fixture.manager.startEmergency(type: .burn)
        await Task.yield()

        fixture.manager.endEmergency()
        fixture.manager.endEmergency()

        XCTAssertEqual(fixture.manager.sessionState, .resolved)
        XCTAssertEqual(fixture.history.incidents.count, 1)
        XCTAssertNil(fixture.store.session)
    }

    func testMissingTrustedContactIsExplicitlyRepresented() async {
        let contacts = FixedContactsService(contacts: [])
        let fixture = makeTestManager(contacts: contacts)
        fixture.manager.startEmergency(type: .injured)
        await Task.yield()

        XCTAssertEqual(fixture.manager.communicationState, .missingTrustedContact)
    }

    func testInvalidIdleTransitionsDoNotCreateAnIncident() {
        let fixture = makeTestManager()

        fixture.manager.pauseEmergency()
        fixture.manager.resumeEmergency()
        fixture.manager.nextStep()
        fixture.manager.endEmergency()

        XCTAssertEqual(fixture.manager.sessionState, .idle)
        XCTAssertTrue(fixture.history.incidents.isEmpty)
    }

    func testDisconnectedWatchStateDoesNotBlockPhoneEmergency() async {
        let fixture = makeTestManager()
        fixture.manager.startEmergency(type: .accident)
        await Task.yield()

        XCTAssertFalse(fixture.manager.watchSyncState.isReachable)
        XCTAssertEqual(fixture.manager.sessionState, .active)
        XCTAssertEqual(fixture.watch.updates.last?.isActive, true)
    }
}
