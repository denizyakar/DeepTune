#if DEBUG
import Observation

/// A blind comparison of the two pitch detectors. The switch only says A or B;
/// which detector each letter stands for is drawn at random per launch and
/// stays hidden until revealed, so knowing which one is new can't steer the verdict.
@Observable
final class DetectorTrial {
    enum Choice: String, CaseIterable {
        case a = "A"
        case b = "B"
    }

    var choice: Choice = .a
    private(set) var isRevealed = false
    private let yinIsA: Bool

    init(yinIsA: Bool = .random()) {
        self.yinIsA = yinIsA
    }

    var detector: PitchDetectorKind { detector(for: choice) }

    func detector(for choice: Choice) -> PitchDetectorKind {
        (choice == .a) == yinIsA ? .yin : .ptrack
    }

    var mapping: String {
        Choice.allCases.map { "\($0.rawValue) = \(detector(for: $0).rawValue)" }.joined(separator: ", ")
    }

    func reveal() {
        isRevealed = true
    }
}
#endif
