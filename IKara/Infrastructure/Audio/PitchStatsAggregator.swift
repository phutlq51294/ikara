//
//  PitchStatsAggregator.swift
//  IKara
//
//  Created by Codex on 18/1/25.
//

import Foundation

/// Biểu diễn một nốt nhạc dựa trên mã MIDI.
struct PitchNote: Equatable {
    let midi: Int
    let frequency: Double

    var name: String {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let index = (midi % 12 + 12) % 12
        return names[index]
    }

    var octave: Int {
        (midi / 12) - 1
    }

    var label: String {
        "\(name)\(octave)"
    }
}

/// Một điểm đo pitch ở thời điểm cụ thể.
struct PitchMeasurement {
    let timestamp: TimeInterval
    let pitchNote: PitchNote
    let confidence: Double
    let rms: Double
}

/// Kết quả tổng hợp dải tông giọng sau khi xử lý toàn bộ mẫu.
struct PitchRangeResult {
    let lowest: PitchMeasurement
    let highest: PitchMeasurement
    let semitoneSpan: Int
    let duration: TimeInterval
    let history: [PitchMeasurement]

    var spanDescription: String {
        guard semitoneSpan > 0 else { return "0" }
        let octaves = semitoneSpan / 12
        let remains = semitoneSpan % 12
        switch (octaves, remains) {
        case (0, _):
            return "\(semitoneSpan) bán cung"
        case (_, 0):
            return "\(octaves) quãng tám"
        default:
            return "\(octaves) quãng tám + \(remains) bán cung"
        }
    }
}

/// Gom và lọc các mẫu pitch realtime, loại nhiễu, xác định tông thấp/cao đáng tin.
final class PitchStatsAggregator {

    private let minConfidence: Double
    private let smoothingWindow: Int
    private let minDuration: TimeInterval
    private let minRMS: Double

    private var measurements: [PitchMeasurement] = []
    private var firstTimestamp: TimeInterval?

    init(
        minConfidence: Double = 0.25,
        smoothingWindow: Int = 5,
        minDuration: TimeInterval = 0.25,
        minRMS: Double = 0.012
    ) {
        self.minConfidence = minConfidence
        self.smoothingWindow = smoothingWindow
        self.minDuration = minDuration
        self.minRMS = minRMS
    }

    func reset() {
        measurements.removeAll(keepingCapacity: true)
        firstTimestamp = nil
    }

    @discardableResult
    func append(sample: PitchSample, at timestamp: TimeInterval) -> PitchMeasurement? {
        guard sample.frequency > 0,
        sample.confidence >= minConfidence,
        sample.rms >= minRMS else {
            return nil
        }

        if firstTimestamp == nil {
            firstTimestamp = timestamp
        }

        let midi = PitchStatsAggregator.frequencyToMIDI(sample.frequency)
        let measurement = PitchMeasurement(
            timestamp: timestamp,
            pitchNote: PitchNote(midi: midi, frequency: sample.frequency),
            confidence: sample.confidence,
            rms: sample.rms
        )

        measurements.append(measurement)
        if measurements.count > 512 {
            measurements.removeFirst(measurements.count - 512)
        }
        return measurement
    }

    func result() -> PitchRangeResult? {
        guard !measurements.isEmpty else {
            return nil
        }

        let smoothed = smooth(measurements)
        guard
            let lowest = smoothed.min(by: { $0.pitchNote.midi < $1.pitchNote.midi }),
            let highest = smoothed.max(by: { $0.pitchNote.midi < $1.pitchNote.midi }),
            let firstTime = firstTimestamp,
            let lastTimestamp = smoothed.last?.timestamp
        else {
            return nil
        }

        let span = max(0, highest.pitchNote.midi - lowest.pitchNote.midi)
        let condensedDuration = max(0, lastTimestamp - firstTime)
        
        // Kiểm tra thời gian tối thiểu
        guard condensedDuration >= minDuration else {
            return nil
        }
        
        return PitchRangeResult(
            lowest: lowest,
            highest: highest,
            semitoneSpan: span,
            duration: condensedDuration,
            history: smoothed
        )
    }
}

// MARK: - Helpers

private extension PitchStatsAggregator {

    func smooth(_ items: [PitchMeasurement]) -> [PitchMeasurement] {
        guard smoothingWindow > 1, items.count >= smoothingWindow else {
            return items
        }

        var result: [PitchMeasurement] = []
        result.reserveCapacity(items.count - smoothingWindow + 1)

        for currentIndex in (smoothingWindow - 1)..<items.count {
            let windowSlice = items[(currentIndex - smoothingWindow + 1)...currentIndex]
            let averageFrequency = windowSlice.reduce(0.0) { $0 + $1.pitchNote.frequency } / Double(windowSlice.count)
            let averageConfidence = windowSlice.reduce(0.0) { $0 + $1.confidence } / Double(windowSlice.count)
            let averageRMS = windowSlice.reduce(0.0) { $0 + $1.rms } / Double(windowSlice.count)

            let midi = PitchStatsAggregator.frequencyToMIDI(averageFrequency)
            let measurement = PitchMeasurement(
                timestamp: items[currentIndex].timestamp,
                pitchNote: PitchNote(midi: midi, frequency: averageFrequency),
                confidence: averageConfidence,
                rms: averageRMS
            )
            result.append(measurement)
        }

        return result
    }

    static func frequencyToMIDI(_ frequency: Double) -> Int {
        guard frequency > 0 else { return 0 }
        let midi = 69 + 12 * log2(frequency / 440.0)
        return Int(round(midi))
    }
}
