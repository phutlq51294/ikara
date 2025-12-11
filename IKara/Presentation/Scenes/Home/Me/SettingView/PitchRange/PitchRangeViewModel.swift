//
//  PitchRangeViewModel.swift
//  IKara
//
//  Created by Codex on 15/02/2025.
//

import Foundation

enum VoiceType: String, CaseIterable, Identifiable {
    case male
    case female

    var id: String { rawValue }

    var title: String {
        switch self {
        case .male: return Localization.voiceTypeMale.localizedString
        case .female: return Localization.voiceTypeFemale.localizedString
        }
    }

    var subtitle: String {
        switch self {
        case .male:
            return Localization.voiceTypeMaleSubtitle.localizedString
        case .female:
            return Localization.voiceTypeFemaleSubtitle.localizedString
        }
    }

    var recommendedRangeText: String {
        switch self {
        case .male: return Localization.voiceTypeMaleRange.localizedString
        case .female: return Localization.voiceTypeFemaleRange.localizedString
        }
    }
}

enum PitchRangePhase {
    case selectingVoiceType
    case ready
    case measuring
    case processing
    case completed
}

final class PitchRangeViewModel: ObservableObject, AudioKitRecorderDelegate {
    @Injected var profileUseCase: ProfileUsecase
    var isRecording: Bool = false
    @Published var statusMessage: String = Localization.selectVoiceTypeToStart.localizedString
    @Published var currentNote: PitchNote?
    @Published var lowestNote: PitchNote?
    @Published var highestNote: PitchNote?
    @Published var result: PitchRangeResult?
    @Published var errorMessage: String?
    @Published var selectedVoiceType: VoiceType?
    @Published var phase: PitchRangePhase = .selectingVoiceType
    @Published var pitchRange: PitchRange?

    private var audioKitRecorder: AudioKitRecorder?
    private var countdownTimer: Timer?
    private var remainingDuration: TimeInterval = 0
    private var detectionStartDate: Date?

    init() {
        audioKitRecorder = AudioKitRecorder()
        audioKitRecorder?.delegate = self
    }

    func selectVoiceType(_ type: VoiceType) {
        selectedVoiceType = type
        phase = .ready
        statusMessage = Localization.showHighestAndLowestNotes.localizedString
        resetMeasurementValues()
    }

    func chooseVoiceTypeAgain() {
        reset()
        statusMessage = Localization.selectVoiceTypeToStart.localizedString
    }

    func tryAgain() {
        resetMeasurementValues()
        
        // Reset trạng thái ghi âm
        isRecording = false
        
        // Thiết lập phase phù hợp
        if selectedVoiceType != nil {
            phase = .ready
            statusMessage = Localization.showHighestAndLowestNotes.localizedString
        } else {
            phase = .selectingVoiceType
            statusMessage = Localization.selectVoiceTypeToStart.localizedString
        }
    }

    func startDetection(maxDuration: TimeInterval = 15.0) {
        guard !isRecording else { return }
        guard selectedVoiceType != nil else {
            phase = .selectingVoiceType
            return
        }

        DispatchQueue.main.async {
            self.resetMeasurementValues()
            self.statusMessage = Localization.startingMicrophone.localizedString
            self.scheduleMaxDurationTimer(maxDuration)
        }
        
        audioKitRecorder?.initVoiceRange()
        self.isRecording = true
        self.phase = .measuring
        self.statusMessage = Localization.singNaturallyFor15Seconds.localizedString
        self.detectionStartDate = Date()
    }

    func stopDetection() {
        audioKitRecorder?.close()
        handleFinish()
    }
    
    deinit {
        stopDetection()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}

extension PitchRangeViewModel {

    private func reset() {
        selectedVoiceType = nil
        phase = .selectingVoiceType
        resetMeasurementValues()
    }

    func resetMeasurementValues() {
        result = nil
        errorMessage = nil
        currentNote = nil
        lowestNote = nil
        highestNote = nil
        cancelMaxDurationTimer()
        detectionStartDate = nil
        remainingDuration = 0
    }

    private func handleFinish() {
        isRecording = false
        cancelMaxDurationTimer()
        
        phase = .processing
        statusMessage = Localization.processingVoiceRange.localizedString
        // Giữ nguyên currentNote, lowestNote, highestNote trong phase .processing
        // để UI vẫn hiển thị các nốt đã đo được
        DispatchQueue.main.async { [weak self] in
            self?.showResult()
        }
    }
    
    private func showResult() {
        // Tắt hiển thị nốt hiện tại khi đã hoàn tất
        currentNote = nil

        guard let lowNote = lowestNote, let highNote = highestNote else {
            result = nil
            statusMessage = Localization.notEnoughData.localizedString
            phase = .completed
            return
        }

        let computedResult = makeResult(lowNote: lowNote, highNote: highNote)
        result = computedResult
        statusMessage = String(
            format: Localization.voiceRangeCompleted.localizedString,
            computedResult.spanDescription
        )
        phase = .completed
    }

    private func makeResult(lowNote: PitchNote, highNote: PitchNote) -> PitchRangeResult {
        let now = Date()
        let duration = detectionStartDate.map { now.timeIntervalSince($0) } ?? 0
        let lowMeasurement = PitchMeasurement(
            timestamp: now.timeIntervalSince1970,
            pitchNote: lowNote,
            confidence: 1.0,
            rms: 0.1
        )
        let highMeasurement = PitchMeasurement(
            timestamp: now.timeIntervalSince1970,
            pitchNote: highNote,
            confidence: 1.0,
            rms: 0.1
        )
        let semitoneSpan = max(0, highNote.midi - lowNote.midi)
        return PitchRangeResult(
            lowest: lowMeasurement,
            highest: highMeasurement,
            semitoneSpan: semitoneSpan,
            duration: duration,
            history: [lowMeasurement, highMeasurement]
        )
    }

    private func scheduleMaxDurationTimer(_ duration: TimeInterval) {
        guard duration > 0 else { return }
        cancelMaxDurationTimer()
        remainingDuration = duration
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            guard let self else { return }
            self.remainingDuration = max(0, self.remainingDuration - 0.1)
            if self.remainingDuration <= 0 {
                timer.invalidate()
                self.countdownTimer = nil
                self.stopDetection()
            }
        }
    }

    private func cancelMaxDurationTimer() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        remainingDuration = 0
    }
    
    func onMidi(_ midi: Int) {
        let note = PitchNote(midi: midi, frequency: 0)
        currentNote = note
        if let low = self.lowestNote {
            if midi < low.midi { self.lowestNote = note }
        } else {
            self.lowestNote = note
        }
        
        if let high = self.highestNote {
            if midi > high.midi { self.highestNote = note }
        } else {
            self.highestNote = note
        }
    }

	func onPitch(_ hz: Double) {
	}

    func onVolume(_ volume: Double) {
    }
    
    func setPitchRange() {
        let facebookId = UserManager.shared.getCurrentUser()?.facebookId ?? ""
        profileUseCase.setPitchRange(facebookId: facebookId, pitchRange: self.pitchRange)
    }
}
