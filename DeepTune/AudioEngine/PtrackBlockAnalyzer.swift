#if DEBUG
import CSoundpipeAudioKit
import Foundation

/// ptrack exactly as PitchTap runs it — the same Soundpipe tracker, created
/// with PitchTap's parameters and fed whole tap buffers — but callable on any
/// block, so debug builds and the recording tests can run it beside YIN.
nonisolated final class PtrackBlockAnalyzer {
    private let tracker: PitchTrackerRef
    private var scratch: [Float] = []

    init(sampleRate: Double) {
        tracker = akPitchTrackerCreate(UInt32(sampleRate), 4096, 20)
    }

    deinit {
        akPitchTrackerDestroy(tracker)
    }

    func analyze(_ block: UnsafeBufferPointer<Float>) -> PitchData {
        // The C API takes a mutable pointer; it only reads the samples.
        scratch.removeAll(keepingCapacity: true)
        scratch.append(contentsOf: block)
        scratch.withUnsafeMutableBufferPointer {
            akPitchTrackerAnalyze(tracker, $0.baseAddress, UInt32($0.count))
        }
        var amplitude: Float = 0
        var pitch: Float = 0
        akPitchTrackerGetResults(tracker, &amplitude, &pitch)
        return PitchData(pitch: pitch, amplitude: amplitude)
    }
}
#endif
