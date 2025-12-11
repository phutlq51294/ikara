//
//  PitchRangeDetector.swift
//  IKara
//
//  Created by Codex on 18/1/25.
//

import AVFoundation

enum PitchRangeDetectorError: Error, LocalizedError {
    case microphonePermissionDenied
    case audioSessionConfigurationFailed(String)
    case engineStartFailed(String)
    case alreadyRunning
    case notRunning

    var errorDescription: String? {
        switch self {
        case .microphonePermissionDenied:
            return "Yêu cầu quyền micro thất bại."
        case .audioSessionConfigurationFailed(let message):
            return "Không cấu hình được phiên audio: \(message)"
        case .engineStartFailed(let message):
            return "Không khởi động được AudioEngine: \(message)"
        case .alreadyRunning:
            return "Đang thu giọng, không thể khởi động lần nữa."
        case .notRunning:
            return "Chưa bắt đầu thu giọng."
        }
    }
}

/// Thu âm từ micro trong 5-10s, tính toán dải tông (thấp nhất/cao nhất).
final class PitchRangeDetector {

    enum State {
        case idle
        case preparing
        case recording(startedAt: Date)
        case finished(result: PitchRangeResult?)
        case failed(message: String)
    }

    private let engine = AVAudioEngine()
    private let session = AVAudioSession.sharedInstance()
    private let processingQueue = DispatchQueue(label: "com.ikara.pitch.detector.processing")
    private let aggregator = PitchStatsAggregator(
        minConfidence: 0.25,
        smoothingWindow: 5,
        minDuration: 0.25,
        minRMS: 0.012
    )
    private var noiseGate = AdaptiveNoiseGate(
        minimumRMS: 0.008,
        relativeBoost: 1.8,
        noiseUpdateAlpha: 0.12,
        signalHoldAlpha: 0.02
    )

    private var analyzer: PitchAnalyzer?
    private var maxDurationTimer: DispatchSourceTimer?

    private(set) var state: State = .idle

    /// Callback cho mỗi mẫu mới để hiển thị waveform/pitch theo thời gian.
    var onSample: ((PitchMeasurement) -> Void)?
    /// Callback khi kết thúc quá trình thu (do tự động hoặc người dùng dừng).
    var onFinish: ((PitchRangeResult?) -> Void)?

    /// Bắt đầu thu và phân tích.
    func start(
        maxDuration: TimeInterval = 30.0,
        completion: @escaping (Result<Void, PitchRangeDetectorError>) -> Void
    ) {
        guard case .idle = state else {
            completion(.failure(.alreadyRunning))
            return
        }

        state = .preparing
        requestMicrophonePermission { [weak self] granted in
            guard let self else { return }
            if !granted {
                let message = PitchRangeDetectorError.microphonePermissionDenied.localizedDescription
                self.state = .failed(message: message)
                completion(.failure(.microphonePermissionDenied))
                return
            }

            do {
                try self.configureSession()
                try self.configureEngine()
                try self.startEngine(maxDuration: maxDuration)
                self.state = .recording(startedAt: Date())
                completion(.success(()))
            } catch let error as PitchRangeDetectorError {
                self.state = .failed(message: error.localizedDescription)
                completion(.failure(error))
            } catch {
                self.state = .failed(message: error.localizedDescription)
                completion(.failure(.engineStartFailed(error.localizedDescription)))
            }
        }
    }

    /// Dừng thu và trả về kết quả cuối cùng.
    func stop(completion: @escaping (Result<PitchRangeResult?, PitchRangeDetectorError>) -> Void) {
        guard case .recording = state else {
            completion(.failure(.notRunning))
            return
        }

        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        maxDurationTimer?.cancel()
        maxDurationTimer = nil
        do {
            try session.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            // Không critical, chỉ log.
        }

        let result = aggregator.result()
        state = .finished(result: result)
        DispatchQueue.main.async { [weak self] in
            self?.onFinish?(result)
        }
        completion(.success(result))
    }

    /// Reset detector về trạng thái idle để có thể bắt đầu lại.
    func reset() {
        // Dừng engine nếu đang chạy
        if engine.isRunning {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
        }
        
        // Hủy timer nếu có
        maxDurationTimer?.cancel()
        maxDurationTimer = nil
        
        // Đặt session về inactive
        do {
            try session.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            // Không critical, chỉ log.
        }
        
        // Reset aggregator và noise gate
        aggregator.reset()
        noiseGate.reset()
        
        // Reset state về idle
        state = .idle
    }
}

// MARK: - Private

private extension PitchRangeDetector {

    func requestMicrophonePermission(_ handler: @escaping (Bool) -> Void) {
        switch session.recordPermission {
        case .granted:
            handler(true)
        case .denied:
            handler(false)
        case .undetermined:
            session.requestRecordPermission { granted in
                DispatchQueue.main.async {
                    handler(granted)
                }
            }
        @unknown default:
            handler(false)
        }
    }

    func configureSession() throws {
        do {
            try session.setCategory(
                .playAndRecord,
                mode: .measurement,
                options: [.defaultToSpeaker, .allowBluetooth]
            )
            try session.setPreferredSampleRate(48_000)
            try session.setPreferredIOBufferDuration(0.005)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            throw PitchRangeDetectorError.audioSessionConfigurationFailed(error.localizedDescription)
        }
    }

    func configureEngine() throws {
        let inputNode = engine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        analyzer = PitchAnalyzer(sampleRate: format.sampleRate)
        aggregator.reset()
        noiseGate.reset()

        inputNode.removeTap(onBus: 0)
        // Buffer size tối ưu: 50ms để cân bằng giữa độ chính xác và tốc độ phản hồi
        let bufferSize = UInt32(format.sampleRate * 0.05) // ~50ms at sample rate
        inputNode.installTap(onBus: 0, bufferSize: bufferSize, format: format) { [weak self] buffer, time in
            self?.processingQueue.async {
                self?.process(buffer: buffer, timestamp: time)
            }
        }

        engine.prepare()
    }

    func startEngine(maxDuration: TimeInterval) throws {
        do {
            try engine.start()
        } catch {
            throw PitchRangeDetectorError.engineStartFailed(error.localizedDescription)
        }

        if maxDuration > 0 {
            let timer = DispatchSource.makeTimerSource(queue: .main)
            timer.schedule(deadline: .now() + maxDuration)
            timer.setEventHandler { [weak self] in
                guard let self else { return }
                self.stop { _ in }
            }
            timer.resume()
            maxDurationTimer = timer
        }
    }

    func process(buffer: AVAudioPCMBuffer, timestamp: AVAudioTime) {
        guard let analyzer else { return }
        guard let sample = analyzer.analyze(buffer: buffer) else { return }

        let hostTime = timestamp.hostTime
        let seconds = AVAudioTime.seconds(forHostTime: hostTime)

        // Kiểm tra cơ bản: frequency và confidence phải hợp lệ
        guard sample.frequency > 0, sample.confidence > 0 else {
            return
        }

        // Kiểm tra frequency range cho C2-B5 (60-2000 Hz để đảm bảo nhận diện các nốt cao)
        guard sample.frequency >= 60 && sample.frequency <= 2000 else {
            return
        }

        // Noise gate để lọc nhiễu - yêu cầu nghiêm ngặt hơn
        guard noiseGate.shouldAccept(sample: sample) else {
            return
        }

        // Yêu cầu confidence tối thiểu - tăng lên để lọc bớt các pitch không ổn định
        guard sample.confidence >= 0.3 else {
            return
        }

        let rawMeasurement = PitchMeasurement(
            timestamp: seconds,
            pitchNote: PitchNote(
                midi: PitchRangeDetector.midiNote(from: sample.frequency),
                frequency: sample.frequency
            ),
            confidence: sample.confidence,
            rms: sample.rms
        )

        // Luôn cố gắng append vào aggregator, nhưng vẫn gửi raw nếu không pass
        let aggregatedMeasurement = aggregator.append(sample: sample, at: seconds) ?? rawMeasurement

        DispatchQueue.main.async { [weak self] in
            self?.onSample?(aggregatedMeasurement)
        }
    }
}

private extension PitchRangeDetector {
    static func midiNote(from frequency: Double) -> Int {
        guard frequency > 0 else { return 0 }
        // Công thức chuẩn: MIDI note = 69 + 12 * log2(frequency / 440.0)
        // Đảm bảo tính nhất quán với PitchStatsAggregator.frequencyToMIDI
        let midi = 69 + 12 * log2(frequency / 440.0)
        return Int(round(midi))
    }
}

private struct AdaptiveNoiseGate {
    private let minimumRMS: Double
    private let relativeBoost: Double
    private let noiseUpdateAlpha: Double
    private let signalHoldAlpha: Double

    private var noiseFloor: Double?

    init(
        minimumRMS: Double,
        relativeBoost: Double,
        noiseUpdateAlpha: Double,
        signalHoldAlpha: Double
    ) {
        self.minimumRMS = minimumRMS
        self.relativeBoost = relativeBoost
        self.noiseUpdateAlpha = noiseUpdateAlpha
        self.signalHoldAlpha = signalHoldAlpha
    }

    mutating func reset() {
        noiseFloor = nil
    }

    mutating func shouldAccept(sample: PitchSample) -> Bool {
        let rms = max(sample.rms, 0)
        if noiseFloor == nil {
            noiseFloor = max(rms, minimumRMS / relativeBoost)
            return false
        }

        guard sample.confidence >= 0.15, sample.frequency > 0 else {
            updateNoiseFloor(to: rms, alpha: noiseUpdateAlpha)
            return false
        }

        let floor = noiseFloor ?? minimumRMS
        let threshold = max(minimumRMS, floor * relativeBoost)

        if rms < threshold {
            updateNoiseFloor(to: rms, alpha: noiseUpdateAlpha)
            return false
        }

        updateNoiseFloor(to: min(rms, floor), alpha: signalHoldAlpha)
        return true
    }

    private mutating func updateNoiseFloor(to newValue: Double, alpha: Double) {
        guard let current = noiseFloor else {
            noiseFloor = newValue
            return
        }
        let clampedAlpha = max(0, min(1, alpha))
        noiseFloor = (1 - clampedAlpha) * current + clampedAlpha * newValue
    }
}
