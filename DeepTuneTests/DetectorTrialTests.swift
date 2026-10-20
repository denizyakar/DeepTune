import XCTest
@testable import DeepTune

@MainActor
final class DetectorTrialTests: XCTestCase {
    func testTheTwoLettersAlwaysMeanDifferentDetectors() {
        for yinIsA in [true, false] {
            let trial = DetectorTrial(yinIsA: yinIsA)
            XCTAssertNotEqual(trial.detector(for: .a), trial.detector(for: .b))
            XCTAssertEqual(trial.detector(for: .a), yinIsA ? .yin : .ptrack)
        }
    }

    func testTheChoiceSelectsItsDetectorAndTheMappingMatches() {
        let trial = DetectorTrial(yinIsA: false)
        XCTAssertEqual(trial.detector, .ptrack, "A is the default choice")
        trial.choice = .b
        XCTAssertEqual(trial.detector, .yin)
        XCTAssertEqual(trial.mapping, "A = ptrack, B = yin")
    }

    func testStaysHiddenUntilRevealed() {
        let trial = DetectorTrial()
        XCTAssertFalse(trial.isRevealed)
        trial.reveal()
        XCTAssertTrue(trial.isRevealed)
    }

    func testTheSessionPassesTheChoiceToTheConductor() throws {
        let suiteName = "DeepTuneTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        addTeardownBlock { defaults.removePersistentDomain(forName: suiteName) }
        let conductor = DetectorRecordingConductor()
        let session = TunerSession(instrument: InstrumentCatalog.guitar6, conductor: conductor, userDefaults: defaults)

        session.setPitchDetector(.yin)
        session.setPitchDetector(.ptrack)
        XCTAssertEqual(conductor.detectors, [.yin, .ptrack])
    }
}

private final class DetectorRecordingConductor: TunerConductorType {
    private(set) var detectors: [PitchDetectorKind] = []

    func pitchUpdates() -> AsyncStream<PitchData> { AsyncStream { $0.finish() } }
    func start() {}
    func stop() {}
    func setTrackingTargetFrequency(_ frequency: Float?) {}
    func recentAudioWindow(duration: TimeInterval) -> AudioSampleWindow? { nil }
    func setRecentAudioCaptureEnabled(_ enabled: Bool) {}
    func setPitchDetector(_ detector: PitchDetectorKind) { detectors.append(detector) }
}
