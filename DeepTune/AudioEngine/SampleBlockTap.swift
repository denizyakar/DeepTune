#if DEBUG
import AudioKit
import AVFoundation

/// Hands each buffer from a node to a main-actor handler, the way PitchTap
/// hands its buffers to ptrack: the same 4096-sample size, on the main queue.
nonisolated final class SampleBlockTap: BaseTap {
    typealias Handler = @MainActor (_ samples: UnsafeBufferPointer<Float>, _ sampleRate: Double) -> Void

    private let handler: Handler

    init(_ input: Node, bufferSize: UInt32 = 4096, handler: @escaping Handler) {
        self.handler = handler
        super.init(input, bufferSize: bufferSize, callbackQueue: .main)
    }

    override func doHandleTapBlock(buffer: AVAudioPCMBuffer, at _: AVAudioTime) {
        guard let channel = buffer.floatChannelData?[0] else { return }
        let samples = UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength))
        let sampleRate = buffer.format.sampleRate
        // BaseTap runs this on the callback queue it was given, which is main.
        MainActor.assumeIsolated {
            handler(samples, sampleRate)
        }
    }
}
#endif
