//
//  PracticeViewModel.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI

class BreathDetailViewModel: ObservableObject, AudioKitRecorderDelegate {
    @Injected var breathUsecase: BreathUsecase
    @Published var percent: Double?
    @Published var phase: BreathPhase = .ready
    @Published var isShowBreath: Bool = false
    @Published var remainingDuration: Double = 0 // milliseconds
    @Published var lastScore: Double = 0 // milliseconds
    @Published var showGuidelineStep: Int = 1 // milliseconds
    @Published var isShowDialogConfirm: Bool = false
    let isSHowBreathGuide = UserDefaults.standard.getBreathGuide()
    
    private var audioKitRecorder: AudioKitRecorder?
    private var countdownTimer: Timer?
    var totalDuration: Double = 0 // milliseconds
    let breath: BreathPart
    var failCount = 0
    var startingCount = 0.0
    
    enum BreathPhase {
        case ready
        case prepare
        case preparing
        case start
        case retry
        case completed
    }
    
    init(breathPath: BreathPart) {
        self.breath = breathPath
        audioKitRecorder = AudioKitRecorder()
        audioKitRecorder?.delegate = self
    }
    
    func onMidi(_ midi: Int) {
    }

	func onPitch(_ hz: Double) {
	}
	
    func onVolume(_ volume: Double) {
        self.percent = Double(volume) // 0 - 32767, không chia
    }
    
    func initBreath() {
        scheduleMaxDurationTimer(Double(breath.duration * 1000))
        audioKitRecorder?.initBreath()
    }
    
    func startBreath() {
        PermissionUtils
            .checkRecordPermission(
                message: Lang.microphonePermission.localizedString
            ) { [weak self] isGrantedRecord in
                guard let self = self else { return }
                if isGrantedRecord {
                    initBreath()
                }
            }
    }
    
    private func scheduleMaxDurationTimer(_ duration: Double) {
        guard duration > 0 else { return }
        cancelMaxDurationTimer()

        totalDuration = duration
        remainingDuration = duration
        failCount = 0
        startingCount = 0

        countdownTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            guard let self = self else {
                // tránh timer chạy hoài nếu self đã bị giải phóng
                timer.invalidate()
                return
            }

            let percent = self.percent ?? 0
            if (phase == .ready) {
                // đổi trạng thái để ẩn nút bắt đầu và retry
                self.phase = .prepare
            }
            if self.phase == .prepare {
                if percent >= 5461 {
                    self.startingCount = 0
                    self.phase = .preparing
                } else {
                    // sau 3s k thở thì dừng bài học
                    self.startingCount += 1
                    if self.startingCount >= 30 {
                        timer.invalidate()
                        self.countdownTimer = nil
                        self.handleFailed()
                        return
                    }
                }
            }

            // ✅ Phase .starting
            if self.phase == .preparing {
                self.phase = .start
            }
            
            if self.phase == .start {
                // Giảm 100ms mỗi tick
                self.remainingDuration = max(0, self.remainingDuration - 100)

                // Hết thời gian
                if self.remainingDuration <= 0 {
                    timer.invalidate()
                    self.countdownTimer = nil
                    self.handleFinish()
                    return
                }

                // --- Logic fail sau 1s ---
                if percent < 5461 && self.remainingDuration < self.totalDuration - 1000 {
                    if percent < 2000 {
                        timer.invalidate()
                        self.countdownTimer = nil
                        self.handleFailed()
                    } else {
                        self.failCount += 1
                        if self.failCount >= 10 {
                            timer.invalidate()
                            self.countdownTimer = nil
                            self.handleFailed()
                        }
                    }
                } else {
                    self.failCount = 0
                }
            }
        }
    }

    
    private func calculateScore() {
        let total = Double(breath.duration)              // tổng thời gian (giây)
        let remaining = remainingDuration / 1000.0       // ms -> giây
        
        guard total > 0 else {
            lastScore = 0
            return
        }
        
        // Thời gian đã thực hiện (clamp 0...total)
        let elapsed = max(0, min(total, total - remaining))
        
        // Tính điểm 0–100
        lastScore = (elapsed  * 100.0) / total
        var breathScore = BreathScore(id: breath.id, score: Int(lastScore.rounded()) )
        breathUsecase.setBreathScore(userId: UserManager.shared.getCurrentUser()?.facebookId ?? "",breathScore: breathScore)
    }
    
    func getTotalStart() -> Int {
        let score = lastScore
        if score < 25 {
            return 0
        } else if score < 50 {
            return 1
        } else if score < 75 {
            return 2
        } else {
            return 3
        }
    }

    private func cancelMaxDurationTimer() {
        audioKitRecorder?.close()
        countdownTimer?.invalidate()
        countdownTimer = nil
        remainingDuration = 0
        totalDuration = 0
        failCount = 0
        startingCount = 0
        percent = 0
    }
    
    private func handleFinish() {
        phase = .completed
        calculateScore()
        cancelMaxDurationTimer()
    }
    
    private func handleFailed() {
        percent = 0
        phase = .retry
        calculateScore()
        cancelMaxDurationTimer()
    }

    func isOnboardingMode() -> Bool {
        return showGuidelineStep <= 2 && !isSHowBreathGuide
    }
 }
