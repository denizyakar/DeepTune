import Foundation

/// Turns microphone blocks into readings with YIN, in the shape the tuner
/// consumes: a pitch and a level on the scale PitchFrameFilter's gate expects.
///
/// It keeps the newest samples across blocks, so the analysis window does not
/// depend on how the audio arrives.
nonisolated struct YINBlockAnalyzer {
    private var detector: YINPitchDetector
    private var history: [Float] = []

    init(sampleRate: Double) {
        detector = YINPitchDetector(configuration: .init(sampleRate: sampleRate))
    }

    var sampleRate: Double { detector.configuration.sampleRate }

    mutating func analyze(_ block: UnsafeBufferPointer<Float>) -> PitchData {
        history.append(contentsOf: block)
        let required = detector.requiredSampleCount
        if history.count > required {
            history.removeFirst(history.count - required)
        }
        let reading = history.withUnsafeBufferPointer { detector.detect($0) }

        var sumOfSquares: Float = 0
        for sample in block { sumOfSquares += sample * sample }
        let rms = (sumOfSquares / Float(max(1, block.count))).squareRoot()
        return PitchData(pitch: reading.frequency, amplitude: PitchFrameFilter.ptrackScaleLevel(rms: rms))
    }
}
