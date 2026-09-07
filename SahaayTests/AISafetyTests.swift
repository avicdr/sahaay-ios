@testable import sahaay
import XCTest

@MainActor
final class AISafetyTests: XCTestCase {
    func testNoAPIKeyDoesNotCallAIAndKeepsLocalGuidance() async {
        let ai = CountingAIService()
        let fixture = makeTestManager(aiService: ai)

        fixture.manager.startEmergency(type: .fire)
        await Task.yield()

        XCTAssertEqual(ai.analyzeCount, 0)
        XCTAssertEqual(fixture.manager.guidanceSource, .local)
        XCTAssertEqual(fixture.manager.aiRequestState, .fallback)
        XCTAssertEqual(fixture.manager.activeResponse?.steps.first?.title, OfflineProtocols.protocolFor(emergencyType: .fire).steps.first?.title)
    }

    func testValidatedAIResponseIsMarkedAsAIEnhanced() async {
        let fixture = makeTestManager(aiConfiguration: FixedAIConfiguration(isAIConfigured: true))

        fixture.manager.startEmergency(type: .choking)
        await Task.yield()
        await Task.yield()

        XCTAssertEqual(fixture.manager.guidanceSource, .ai)
        XCTAssertEqual(fixture.manager.aiRequestState, .success)
        XCTAssertEqual(fixture.manager.guidanceState, .available)
    }

    func testTimeoutKeepsLocalGuidance() async {
        let fixture = makeTestManager(
            aiService: ClassifiedFailingAIService(error: .timedOut),
            aiConfiguration: FixedAIConfiguration(isAIConfigured: true)
        )

        fixture.manager.startEmergency(type: .severeBleeding)
        await Task.yield()
        await Task.yield()

        XCTAssertEqual(fixture.manager.guidanceSource, .local)
        XCTAssertEqual(fixture.manager.aiRequestState, .timedOut)
        XCTAssertEqual(fixture.manager.guidanceState, .fallback)
    }

    func testRateLimitKeepsLocalGuidance() async {
        let fixture = makeTestManager(
            aiService: ClassifiedFailingAIService(error: .rateLimited),
            aiConfiguration: FixedAIConfiguration(isAIConfigured: true)
        )

        fixture.manager.startEmergency(type: .burn)
        await Task.yield()
        await Task.yield()

        XCTAssertEqual(fixture.manager.guidanceSource, .local)
        XCTAssertEqual(fixture.manager.aiRequestState, .rateLimited)
    }

    func testMalformedResponseIsDiscardedForLocalProtocol() async {
        var malformed = TestFixtures.response()
        malformed = EmergencyResponse(
            severity: malformed.severity,
            immediateAction: malformed.immediateAction,
            steps: malformed.steps,
            shouldCallEmergencyServices: false,
            shouldNotifyTrustedContacts: true,
            reassurance: malformed.reassurance
        )
        let fixture = makeTestManager(
            aiService: ImmediateAIService(response: malformed),
            aiConfiguration: FixedAIConfiguration(isAIConfigured: true)
        )

        fixture.manager.startEmergency(type: .unconscious)
        await Task.yield()
        await Task.yield()

        XCTAssertEqual(fixture.manager.guidanceSource, .local)
        XCTAssertEqual(fixture.manager.aiRequestState, .invalidResponse)
    }

    func testUnsafeResponseIsDiscardedForLocalProtocol() async {
        let unsafe = EmergencyResponse(
            severity: .high,
            immediateAction: "Do not call emergency services.",
            steps: [EmergencyStep(order: 1, title: "Wait", action: "Wait for symptoms to pass.")],
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Stay calm."
        )
        let fixture = makeTestManager(
            aiService: ImmediateAIService(response: unsafe),
            aiConfiguration: FixedAIConfiguration(isAIConfigured: true)
        )

        fixture.manager.startEmergency(type: .allergicReaction)
        await Task.yield()
        await Task.yield()

        XCTAssertEqual(fixture.manager.guidanceSource, .local)
        XCTAssertEqual(fixture.manager.aiRequestState, .unsafeResponse)
    }
}
