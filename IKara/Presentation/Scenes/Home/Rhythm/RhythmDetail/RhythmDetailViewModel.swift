//
//  PracticeViewModel.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Foundation

class RhythmDetailViewModel: ObservableObject {
    @Published var phase: RhythmPhase = .ready
    @Published var rhythmPart: RhythmPart?
    @Published var rhythmParts: [RhythmPart]
    @Published var scrollOffset: CGFloat = 0
    @Published var evaluationMessage: String = ""
    @Published var accuracyScore: Int = 0
    @Published var userBeats: [UserBeat] = []
    @Published var showPerfectAnimation: Bool = false
    @Published var perfectCount: Int = 0
    @Published var lateCount: Int = 0
    @Published var earlyCount: Int = 0
    @Published var missedCount: Int = 0
    @Published var isHideRhythmIntro = UserDefaults.standard.isHideRhythmIntro()
    @Published var isClearVisualView: Bool = false
    var playableBeats: [BeatType] = []
    
    let beatSpacing: CGFloat = 86.w
    let msForTimer: Double = 17
    @Published var measures: [Measure] = []
    @Injected var rhythmUsecase: RhythmUsecase

    var audioKitRecorder: AudioKitRecorder?
    var pixelsPerSecond: CGFloat = 0
    var remainingDuration: Double = 0
    var totalDuration: Double = 0
    var startTime: Date?
    var allBeats: [BeatType] = []
    var currentBeatIndex: Int = 0
    var evaluationResetWorkItem: DispatchWorkItem?
    var checkedMissedBeats: Set<Int> = [] // Track các beat đã check missed
    var checkedRestBeats: Set<Int> = [] // Track các rest đã check để hiển thị "Nghỉ ngơi"
    var consecutivePerfectCount: Int = 0
    var totalEvaluableBeats: Int = 0
    var perfectBeatCount: Int = 0
    let user = UserManager.shared.getCurrentUser()
    
    enum RhythmPhase {
        case ready
        case start
        case retry
        case completed
    }
    
    init(rhythmParts: [RhythmPart], rhythmPart: RhythmPart? = nil) {
        self.rhythmPart = rhythmPart
        self.rhythmParts = rhythmParts
        audioKitRecorder = AudioKitRecorder()
        audioKitRecorder?.initRhythm()
        measures = rhythmPart?.parsePattern() ?? [ ]
        initializeTimer()
    }
    
    func initRhythm() {
        phase = .start
        calculatePixelsPerMillisecond()
        scrollOffset = 0
        accuracyScore = 0
        perfectBeatCount = 0
        consecutivePerfectCount = 0
        perfectCount = 0
        lateCount = 0
        earlyCount = 0
        missedCount = 0
        showPerfectAnimation = false
        startTimer()
    }
    
    func retryPart() {
        phase = .ready
        scrollOffset = 0
        userBeats.removeAll()
        showPerfectAnimation = false
        startTime = nil
        initializeTimer()
    }
    
    func nextPart() {
        phase = .ready
        if let currentPart = self.rhythmPart,
           let currentIndex = self.rhythmParts.firstIndex(where: { $0.id == currentPart.id }),
           currentIndex + 1 < self.rhythmParts.count {
            let nextPart = self.rhythmParts[currentIndex + 1]
            self.rhythmPart = nextPart
        }
        userBeats.removeAll()
        showPerfectAnimation = false
        measures = rhythmPart?.parsePattern() ?? [ ]
        scrollOffset = 0
        initializeTimer()
    }
    
    func isNotLastPart() -> Bool {
        if let currentPart = self.rhythmPart,
           let currentIndex = self.rhythmParts.firstIndex(where: { $0.id == currentPart.id }),
           currentIndex + 1 < self.rhythmParts.count {
            return true
        }
        return false
    }
    
    private func calculatePixelsPerMillisecond() {
        // 1. Lấy hết beat chính (beat + rest)
        let allBeatsFromMeasures = measures.flatMap { $0.beats }
        let mainBeats = allBeatsFromMeasures.filter { beatType in
            beatType == .beat || beatType == .rest
        }
        
        let mainBeatCount = mainBeats.count
        guard mainBeatCount > 0 else {
            pixelsPerSecond = 0
            return
        }
        
        // 2. Mỗi "slot" beat chính trên UI: width beatWidth + spacing
        let beatVisualWidth: CGFloat = beatWidth
        let beatSlotWidth: CGFloat = beatVisualWidth + beatSpacing
        let mainBeatCountCGFloat = CGFloat(mainBeatCount)
        let totalWidth: CGFloat = mainBeatCountCGFloat * beatSlotWidth
        
        // 3. totalDuration đang tính theo beat chính (ms)
        //    -> đổi sang giây để ra pixels/second
        let millisecondsPerSecond: Double = 1000.0
        
        let beatSubCount = allBeats.filter { $0 == .beatSub }.count
        var newTotalDuration = Double(0)
        if beatSubCount > 0 {
            newTotalDuration = totalDuration - 2000
        } else {
            newTotalDuration = totalDuration - 1000
        }
        
        let totalDurationSeconds = newTotalDuration / millisecondsPerSecond
        guard totalDurationSeconds > 0 else {
            pixelsPerSecond = beatSlotWidth // fallback
            return
        }
        
        // 4. Tốc độ scroll: đi hết totalWidth trong totalDurationSeconds
        let totalDurationSecondsCGFloat = CGFloat(totalDurationSeconds)
        pixelsPerSecond = totalWidth / totalDurationSecondsCGFloat
    }

    func calculateBeatPosition(at beatIndex: Int) -> CGFloat {
        // Mỗi beat có width beatWidth + spacing
        let beatSlotWidth: CGFloat = beatWidth + beatSpacing
        return CGFloat(beatIndex) * beatSlotWidth
    }
    
    // Lấy BeatType tại index trong pattern
    func getBeatType(at beatIndex: Int) -> BeatType? {
        var currentIndex = 0
        for measure in measures {
            for beatType in measure.beats {
                if currentIndex == beatIndex {
                    return beatType
                }
                currentIndex += 1
            }
        }
        return nil
    }
    
    func showEvaluationMessage(_ message: String) {
        DispatchQueue.main.async {
            self.evaluationResetWorkItem?.cancel()
            self.evaluationMessage = message
            
            let workItem = DispatchWorkItem { [weak self] in
                self?.evaluationMessage = ""
                self?.evaluationResetWorkItem = nil
            }
            
            self.evaluationResetWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: workItem)
        }
    }
    
    private func hasUserBeatForBeat(
        beatPosition: CGFloat,
        beatSlotEnd: CGFloat,
        beatVisualWidth: CGFloat
    ) -> Bool {
        return userBeats.contains { userBeat in
            let userBeatEndPosition = userBeat.offset + beatVisualWidth
            return userBeatEndPosition > beatPosition && userBeat.offset < beatSlotEnd
        }
    }

    // Kiểm tra xem có beat nào đã bị miss không (chưa được nhấn và đã vượt quá một nửa)
    func checkMissedBeats(currentOffset: CGFloat) {
        let allBeatsPositions = calculateAllBeatsPositions()
        let beatVisualWidth: CGFloat = beatWidth
        let beatSlotWidth: CGFloat = beatVisualWidth + beatSpacing
        
        // Tìm beat index hiện tại dựa vào scrollOffset
        for (beatIndex, beatPosition) in allBeatsPositions.enumerated() {
            // Chỉ check các beat đã vượt qua
            guard currentOffset > beatPosition else { continue }
            
            guard let beatType = getBeatType(at: beatIndex) else { continue }
            
            // Nếu đã check beat này rồi thì skip
            guard !checkedMissedBeats.contains(beatIndex) else { continue }
            
            // Chỉ check beat và beatSub (cả 2 đều có thể đánh và tính điểm)
            guard beatType == .beat || beatType == .beatSub else { continue }
            
            // Tính điểm giữa của beat (beatPosition + beatWidth / 2)
            let beatMidPoint = beatPosition + beatSlotWidth / 2
            let beatSlotEnd = beatPosition + beatSlotWidth
            
            // Nếu scrollOffset đã vượt quá một nửa của beat
            if currentOffset > beatMidPoint {
                let hasUserBeat = hasUserBeatForBeat(
                    beatPosition: beatPosition,
                    beatSlotEnd: beatSlotEnd,
                    beatVisualWidth: beatVisualWidth
                )
                
                // Nếu không có userBeat cho beat này → đã miss
                if !hasUserBeat {
                    resetPerfectCombo()
                    showEvaluationMessage(Localization.rhythmMissed.localizedString)
                    checkedMissedBeats.insert(beatIndex)
                    updateMissedCount()
                }
            }
        }
    }
    
    func closeAudioKit() {
        audioKitRecorder?.close()
        audioKitRecorder = nil
    }
}
