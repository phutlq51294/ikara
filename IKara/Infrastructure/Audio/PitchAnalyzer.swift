//
//  PitchAnalyzer.swift
//  IKara
//
//  Created by Codex on 18/1/25.
//

import AVFoundation
import Accelerate

/// Kết quả phân tích pitch cho một buffer audio.
struct PitchSample {
    let frequency: Double
    let confidence: Double
    let rms: Double
    let frameCount: Int
}

/// Phân tích buffer âm thanh bằng SNAC (ưu tiên) và YIN (fallback). SNAC chính xác hơn cho giọng hát.
/// Thuần Swift, không block thread real-time.
final class PitchAnalyzer {

    private let sampleRate: Double
    private let minFrequency: Double
    private let maxFrequency: Double
    private let yinThreshold: Float
    private let harmonicConstant: Float

    /// Số mẫu tối đa dùng để tính toán. Giữ vừa đủ để realtime.
    private let maxFrameCapacity: Int

    init(
        sampleRate: Double,
        minFrequency: Double = 40.0,
        maxFrequency: Double = 2000.0,
        yinThreshold: Float = 0.15,
        harmonicConstant: Float = 0.75,
        maxFrameCapacity: Int = 4096
    ) {
        self.sampleRate = sampleRate
        self.minFrequency = minFrequency
        self.maxFrequency = maxFrequency
        self.yinThreshold = yinThreshold
        self.harmonicConstant = harmonicConstant
        self.maxFrameCapacity = maxFrameCapacity
    }

    /// Trả về `PitchSample` nếu tìm được tần số hợp lệ trong buffer.
    func analyze(buffer: AVAudioPCMBuffer) -> PitchSample? {
        guard let channelPointer = buffer.floatChannelData?[0] else {
            return nil
        }

        let frameLength = min(Int(buffer.frameLength), maxFrameCapacity)
        guard frameLength > 0 else { return nil }

        let vector = UnsafeBufferPointer(start: channelPointer, count: frameLength)

        let rms = calculateRMS(vector: vector)
        // Lọc nhiễu: tăng threshold để lọc bớt các tín hiệu yếu
        if rms < 0.0025 {
            return PitchSample(frequency: 0, confidence: 0, rms: Double(rms), frameCount: frameLength)
        }

        // Thử SNAC trước (chính xác hơn cho giọng hát)
        if let snacResult = snac(vector: vector, frameLength: frameLength) {
            return PitchSample(
                frequency: snacResult.frequency,
                confidence: Double(snacResult.clarity),
                rms: Double(rms),
                frameCount: frameLength
            )
        }
        // Fallback về YIN nếu SNAC không tìm thấy
        if let frequency = yin(vector: vector, frameLength: frameLength) {
            return PitchSample(
                frequency: frequency,
                confidence: Double(confidenceEstimate(for: frequency, frameLength: frameLength)),
                rms: Double(rms),
                frameCount: frameLength
            )
        }

        return nil
    }
}

// MARK: - Private helpers

private extension PitchAnalyzer {
    func calculateRMS(vector: UnsafeBufferPointer<Float>) -> Float {
        var rms: Float = 0
        vDSP_rmsqv(vector.baseAddress!, 1, &rms, vDSP_Length(vector.count))
        return rms
    }

    // MARK: - SNAC
    struct SNACResult {
        let frequency: Double
        let clarity: Float
    }

    func snac(vector: UnsafeBufferPointer<Float>, frameLength: Int) -> SNACResult? {
        let samples = Array(vector)
        let snacArray = computeSNAC(samples)
        let (lags, peaks) = findKeyMaxima(snacArray)

        guard !lags.isEmpty else { return nil }

        let (tauBest, clarity) = findBestPeak(lags: lags, peaks: peaks)

        guard tauBest > 0 else { return nil }

        var frequency = Double(sampleRate) / Double(tauBest)
        // Kiểm tra harmonic nếu clarity thấp (< 0.45), chọn fundamental nếu clarity tốt hơn
        if clarity < 0.45 && frequency > 400 {
            let fundamentalCandidate = frequency / 2.0
            if fundamentalCandidate >= minFrequency {
                let fundamentalTau = Float(sampleRate / fundamentalCandidate)
                var bestIndex: Int?
                var minDiff: Float = Float.greatestFiniteMagnitude
                for index in 0..<lags.count {
                    let diff = abs(lags[index] - fundamentalTau)
                    if diff < minDiff {
                        minDiff = diff
                        bestIndex = index
                    }
                }
                // Chọn fundamental nếu clarity tốt hơn harmonic đáng kể
                if let idx = bestIndex, minDiff < 1.2, peaks[idx] > clarity * 1.2 {
                    frequency = fundamentalCandidate
                }
            }
        }
        // Tăng threshold để lọc bớt các pitch không ổn định
        let clarityThreshold: Float = frequency >= 500 ? 0.35 : 0.4
        guard frequency >= minFrequency, frequency <= maxFrequency, clarity >= clarityThreshold else {
            return nil
        }

        return SNACResult(frequency: frequency, clarity: clarity)
    }

    func computeSNAC(_ samples: [Float]) -> [Float] {
        let tauMax = Int(sampleRate / minFrequency) + 1
        let maxIndex = min(tauMax, samples.count - 1)
        guard maxIndex > 0 else { return [] }
        let snacSize = min(maxIndex, 2048) // Giới hạn kích thước để tối ưu tốc độ
        var snac = [Float](repeating: 0.0, count: snacSize)
        let acf = computeACF(samples)
        let norm = computeNormalization(samples)

        let acfCenter = acf.count / 2

        for tau in 1..<snacSize {
            guard tau + acfCenter < acf.count, tau < norm.count else { continue }
            let denominator = norm[tau]
            if denominator > 0.0001 {
                snac[tau] = 2.0 * acf[tau + acfCenter] / denominator
            }
        }

        return snac
    }

    func computeACF(_ inputSignal: [Float]) -> [Float] {
        let resultSize = 2 * inputSignal.count - 1
        var result = [Float](repeating: 0, count: resultSize)

        let signalPad = [Float](repeating: 0.0, count: inputSignal.count - 1)
        let signalPadded = signalPad + inputSignal + signalPad

        vDSP_conv(
            signalPadded, 1,
            inputSignal, 1,
            &result, 1,
            vDSP_Length(resultSize),
            vDSP_Length(inputSignal.count)
        )

        return result
    }

    func computeNormalization(_ samples: [Float]) -> [Float] {
        var sum: Float = 0.0
        for sample in samples {
            sum += 2.0 * sample * sample
        }

        var normalization = [Float](repeating: 0.0, count: samples.count)
        guard !samples.isEmpty else { return normalization }

        normalization[0] = sum

        for index in 1..<samples.count {
            let reverseIndex = samples.count - index - 1
            guard reverseIndex >= 0 && reverseIndex < samples.count else { continue }
            let prevSampleSquared = samples[index - 1] * samples[index - 1]
            let reverseSampleSquared = samples[reverseIndex] * samples[reverseIndex]
            normalization[index] = normalization[index - 1] - prevSampleSquared - reverseSampleSquared
        }

        return normalization
    }

    func findKeyMaxima(_ data: [Float]) -> (lags: [Float], peaks: [Float]) {
        var keyMaximaLags: [Float] = []
        var keyMaximaPeaks: [Float] = []

        var newPeakIncoming = false
        var currentBestPeak: Float = 0.0
        var currentBestTau = -1

        for tau in 0..<(data.count - 1) {
            newPeakIncoming = newPeakIncoming || ((data[tau] < 0) && (data[tau + 1] > 0))

            if newPeakIncoming {
                if data[tau] > currentBestPeak {
                    currentBestPeak = data[tau]
                    currentBestTau = tau
                }

                let zeroCrossing = (data[tau] > 0) && (data[tau + 1] < 0)

                if zeroCrossing {
                    guard currentBestTau > 0, currentBestTau < data.count - 1 else {
                        newPeakIncoming = false
                        currentBestPeak = 0.0
                        currentBestTau = -1
                        continue
                    }
                    let (tauEst, peakEst) = approximateTruePeak(currentBestTau, data: data)
                    keyMaximaLags.append(tauEst)
                    keyMaximaPeaks.append(peakEst)
                    newPeakIncoming = false
                    currentBestPeak = 0.0
                    currentBestTau = -1
                }
            }
        }

        if keyMaximaLags.count <= 1, let maxValue = data.max(), let maxIndex = data.firstIndex(of: maxValue) {
            if keyMaximaLags.count == 1 && data[Int(keyMaximaLags[0])] < maxValue {
                keyMaximaLags.removeAll()
                keyMaximaPeaks.removeAll()
            }
            if maxIndex > 0 && maxIndex < data.count - 1 {
                let (tauEst, peakEst) = approximateTruePeak(maxIndex, data: data)
                keyMaximaLags.append(tauEst)
                keyMaximaPeaks.append(peakEst)
            }
        }

        return (lags: keyMaximaLags, peaks: keyMaximaPeaks)
    }

    func approximateTruePeak(_ tau: Int, data: [Float]) -> (tauEst: Float, peakEst: Float) {
        guard tau > 0 && tau < data.count - 1 else {
            return (tauEst: Float(tau), peakEst: data[tau])
        }

        let alpha = data[tau - 1]
        let beta = data[tau]
        let gamma = data[tau + 1]

        let denominator = alpha - 2.0 * beta + gamma
        guard abs(denominator) > 0.0001 else {
            return (tauEst: Float(tau), peakEst: beta)
        }

        let peakOffset = 0.5 * ((alpha - gamma) / denominator)
        let peakEst = min(1.0, beta - 0.25 * (alpha - gamma) * peakOffset)
        let tauEst = Float(tau) + peakOffset

        return (tauEst, peakEst)
    }

    func findBestPeak(lags: [Float], peaks: [Float]) -> (tauBest: Float, clarity: Float) {
        guard !peaks.isEmpty, let maxPeak = peaks.max() else {
            return (tauBest: 0, clarity: 0)
        }

        let threshold = harmonicConstant * maxPeak
        // Ưu tiên peak có clarity cao nhất để tránh luôn chọn fundamental thấp hơn
        var candidates: [(lag: Float, peak: Float)] = []
        for index in 0..<peaks.count where peaks[index] > threshold {
            candidates.append((lag: lags[index], peak: peaks[index]))
        }
        if !candidates.isEmpty {
            // Sắp xếp theo peak giảm dần, yêu cầu clarity >= 0.35 để tránh nhảy lung tung
            let sorted = candidates.sorted { $0.peak > $1.peak }
            if sorted[0].peak >= 0.35 {
                return (tauBest: sorted[0].lag, clarity: sorted[0].peak)
            }
        }
        // Chỉ trả về nếu maxPeak đủ cao để đảm bảo độ tin cậy
        if maxPeak >= 0.35, let bestIndex = peaks.firstIndex(of: maxPeak) {
            return (tauBest: lags[bestIndex], clarity: maxPeak)
        }
        // Fallback: chỉ trả về nếu peak đầu tiên đủ cao
        if peaks[0] >= 0.35 {
            return (tauBest: lags[0], clarity: peaks[0])
        }
        return (tauBest: 0, clarity: 0)
    }

    func yin(vector: UnsafeBufferPointer<Float>, frameLength: Int) -> Double? {
        let tauRange = validTauRange(for: frameLength)
        guard tauRange.max > tauRange.min else { return nil }

        var difference = [Float](repeating: 0, count: tauRange.max + 1)
        var cumulative = [Float](repeating: 0, count: tauRange.max + 1)

        fillDifference(&difference, vector: vector, frameLength: frameLength, tauRange: tauRange)
        fillCumulative(&cumulative, difference: difference, tauRange: tauRange)

        let tauEstimate = estimateTau(cumulative: cumulative, tauRange: tauRange)

        guard tauEstimate > 0 else { return nil }

        let frequency = sampleRate / Double(tauEstimate)
        guard frequency >= minFrequency, frequency <= maxFrequency else { return nil }
        return frequency
    }

    func validTauRange(for frameLength: Int) -> (min: Int, max: Int) {
        let tauMin = Int(sampleRate / maxFrequency)
        let tauMax = min(Int(sampleRate / minFrequency), frameLength - 1)
        if tauMax <= tauMin || tauMax >= frameLength {
            return (0, 0)
        }
        return (tauMin, tauMax)
    }

    func fillDifference(
        _ difference: inout [Float],
        vector: UnsafeBufferPointer<Float>,
        frameLength: Int,
        tauRange: (min: Int, max: Int)
    ) {
        for tau in tauRange.min...tauRange.max {
            var sum: Float = 0
            for sampleIndex in 0..<(frameLength - tau) {
                let delta = vector[sampleIndex] - vector[sampleIndex + tau]
                sum += delta * delta
            }
            difference[tau] = sum
        }
    }

    func fillCumulative(
        _ cumulative: inout [Float],
        difference: [Float],
        tauRange: (min: Int, max: Int)
    ) {
        cumulative[tauRange.min] = 1.0
        var runningSum: Float = difference[tauRange.min]
        for tau in (tauRange.min + 1)...tauRange.max {
            runningSum += difference[tau]
            let tauIndex = tau - tauRange.min + 1
            if runningSum == 0 {
                cumulative[tau] = 1.0
            } else {
                cumulative[tau] = difference[tau] * Float(tauIndex) / runningSum
            }
        }
    }

    func estimateTau(cumulative: [Float], tauRange: (min: Int, max: Int)) -> Int {
        var candidates: [(tau: Int, value: Float)] = []
        for tau in tauRange.min...tauRange.max where cumulative[tau] < yinThreshold {
            var candidate = tau
            var foundLocalMin = false
            while candidate + 1 <= tauRange.max, cumulative[candidate + 1] < cumulative[candidate] {
                candidate += 1
                foundLocalMin = true
            }
            if foundLocalMin {
                candidates.append((tau: candidate, value: cumulative[candidate]))
            }
        }
        if let best = candidates.min(by: { $0.value < $1.value }), best.value < yinThreshold * 0.75 {
            return best.tau
        }
        var bestTau = tauRange.min
        var bestValue = cumulative[tauRange.min]
        for tau in tauRange.min...tauRange.max where cumulative[tau] < bestValue {
            bestTau = tau
            bestValue = cumulative[tau]
        }
        return bestValue < yinThreshold * 1.1 ? bestTau : 0 // Tăng threshold để lọc bớt
    }
    func confidenceEstimate(for frequency: Double, frameLength: Int) -> Float {
        let cycles = (Double(frameLength) / sampleRate) * frequency
        let normalized = min(max(Float(cycles - 1.0) / 7.0, 0.0), 1.0)
        // Giảm confidence cho tín hiệu yếu, yêu cầu tối thiểu 2 chu kỳ
        let baseConfidence = cycles < 1.5 ? normalized * 0.4 : normalized * 0.8
        return cycles >= 2.0 ? baseConfidence : baseConfidence * 0.6
    }
}
