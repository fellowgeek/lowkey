import Accelerate
import os

enum SpeechAudio {
    static let sampleRate = 16_000
    static let minimumSamples = sampleRate * 4 / 10

    static func rms(_ samples: ArraySlice<Float>) -> Float {
        samples.isEmpty ? 0 : vDSP.rootMeanSquare(samples)
    }

    static func trimmed(_ samples: [Float]) -> [Float] {
        guard samples.count >= minimumSamples else { return [] }
        let frame = sampleRate / 50
        let padding = sampleRate / 10
        let levels = stride(from: 0, to: samples.count, by: frame).map { start in
            rms(samples[start..<min(start + frame, samples.count)])
        }
        let sorted = levels.sorted()
        let noise = sorted[sorted.count / 10]
        let threshold = min(0.006, max(0.00015, noise * 1.8))
        guard let peak = sorted.last,
              let first = levels.firstIndex(where: { $0 >= threshold }),
              let last = levels.lastIndex(where: { $0 >= threshold }) else { return [] }
        let speech = samples[max(0, first * frame - padding)..<min(samples.count, (last + 1) * frame + padding)]
        let gain = min(16, 0.035 / peak)
        if gain > 1 { return speech.map { min(1, max(-1, $0 * gain)) } }
        return Array(speech)
    }
}

// The audio callback writes here while the UI takes rolling snapshots for previews.
final class RecordingAudio: Sendable {
    private let storage = OSAllocatedUnfairLock(initialState: [Float]())

    func append(_ buffer: [Float]) {
        storage.withLock { $0.append(contentsOf: buffer) }
    }

    func preview(after lastCount: Int) -> (count: Int, samples: [Float])? {
        storage.withLock { samples in
            guard samples.count - lastCount >= SpeechAudio.sampleRate * 5 / 4 else { return nil }
            return (samples.count, Array(samples.suffix(SpeechAudio.sampleRate * 8)))
        }
    }

    func snapshot() -> [Float] {
        storage.withLock { $0 }
    }
}
