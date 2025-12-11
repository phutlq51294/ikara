//
//  RhythmDetailViewModel+Timer.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Foundation

// MARK: - Timer Extension
extension RhythmDetailViewModel {
    func initializeTimer() {
        // Khởi tạo dữ liệu (không dùng timer nữa, dùng displayLink trong UIView)
        startTime = Date()
        
        // Tạo danh sách tất cả các beats từ pattern
        allBeats.removeAll()
        playableBeats.removeAll()
        
        for measure in measures {
            allBeats.append(contentsOf: measure.beats)
        }
        // Tính cả beat và beatSub (cả 2 đều có thể đánh và tính điểm)
        totalEvaluableBeats = allBeats.filter { $0 == .beat || $0 == .beatSub }.count
        playableBeats = allBeats.filter { $0 == .beat || $0 == .rest }
        let beatCount = Double(playableBeats.count)
        
        let beatSubCount = allBeats.filter { $0 == .beatSub }.count
        if beatSubCount > 0 {
            totalDuration = beatCount * 1000 + 1000
            remainingDuration = beatCount * 1000 + 1000
        } else {
            totalDuration = beatCount * 1000
            remainingDuration = beatCount * 1000
        }
    }
    
    func startTimer() {
        startTime = Date()
        currentBeatIndex = 0
        checkedMissedBeats.removeAll()
        checkedRestBeats.removeAll()
        perfectBeatCount = 0
        accuracyScore = 0
        consecutivePerfectCount = 0
        remainingDuration = totalDuration
    }
    
    // Hàm public để gọi từ displayLink trong UIView
    func processTimerTick(elapsedTime: TimeInterval) {
        let beatDuration: Double = 1.0
        playBeatIfNeeded(elapsedTime: elapsedTime, beatDuration: beatDuration)
    }
    
    func playBeatIfNeeded(
        elapsedTime: TimeInterval,
        beatDuration: Double
    ) {
        // Dùng index trên playableBeats (chỉ beat + rest)
        guard currentBeatIndex < playableBeats.count else { return }
        
        guard pixelsPerSecond > 0 else { return }
        
        let beatSlotWidth = beatWidth + beatSpacing
        let beatPosition = CGFloat(currentBeatIndex) * beatSlotWidth
        let playheadOffset: CGFloat = 8.h // Khoảng cách từ beat đầu tiên đến playhead
        
        let scrollOffsetWhenAtPlayhead = beatPosition - playheadOffset
        
        let timeWhenScrollReachesPlayhead: Double
        if currentBeatIndex == 0 {
            // Beat đầu tiên: scrollOffset = 8.h khi đến playhead
            timeWhenScrollReachesPlayhead = Double(playheadOffset) / Double(pixelsPerSecond)
        } else {
            // Beat thứ n: scrollOffset = beatPosition - 8.h khi đến playhead
            guard scrollOffsetWhenAtPlayhead >= 0 else { return }
            timeWhenScrollReachesPlayhead = Double(scrollOffsetWhenAtPlayhead) / Double(pixelsPerSecond)
        }
        
        // Thời điểm phát = timeWhenScrollReachesPlayhead - một offset nhỏ để phát sớm một chút
        let audioSyncOffset: Double = 0 // Offset nhỏ để đồng bộ (giây)
        let expectedPlayTime = max(0, timeWhenScrollReachesPlayhead - audioSyncOffset)
        guard elapsedTime >= expectedPlayTime else { return }
        
        // 🔹 Xác định playBeat hay playRest dựa trên time signature
        let shouldPlayBeat = shouldPlayBeatForCurrentIndex(currentBeatIndex)
        
        if shouldPlayBeat {
            audioKitRecorder?.playBeat()
        } else {
            audioKitRecorder?.playRest()
        }
        
        currentBeatIndex += 1
    }
    
    // 🔹 Xác định có nên playBeat hay playRest dựa trên time signature
    private func shouldPlayBeatForCurrentIndex(_ beatIndex: Int) -> Bool {
        guard let rhythmPart = rhythmPart else {
            return false
        }
        
        let timeSignature = rhythmPart.timeSignature
        
        // Tính beat index trong measure hiện tại
        var currentMeasureIndex = 0
        var beatCountInCurrentMeasure = 0
        var totalBeatsProcessed = 0
        
        for measure in measures {
            let mainBeatsInMeasure = measure.beats.filter { $0 == .beat || $0 == .rest }.count
            
            if totalBeatsProcessed + mainBeatsInMeasure > beatIndex {
                // Beat hiện tại nằm trong measure này
                beatCountInCurrentMeasure = beatIndex - totalBeatsProcessed + 1 // +1 vì index bắt đầu từ 0
                break
            }
            
            totalBeatsProcessed += mainBeatsInMeasure
            currentMeasureIndex += 1
        }
        
        // Xác định dựa trên time signature
        switch timeSignature.numerator {
        case 4 where timeSignature.denominator == 4:
            // 4/4: nhịp 1 playBeat, nhịp 2-4 playRest
            return beatCountInCurrentMeasure == 1
            
        case 3 where timeSignature.denominator == 4:
            // 3/4: nhịp 1 playBeat, nhịp 2-3 playRest
            return beatCountInCurrentMeasure == 1
            
        case 6 where timeSignature.denominator == 8:
            // 6/8: nhịp 1 playBeat, nhịp 2-3 playRest, nhịp 4 playBeat, nhịp 5-6 playRest
            return beatCountInCurrentMeasure == 1 || beatCountInCurrentMeasure == 4
            
        default:
            // Default: nhịp đầu playBeat, các nhịp sau playRest
            return beatCountInCurrentMeasure == 1
        }
    }
    
    func handleFinish() {
        if accuracyScore >= 50 {
            phase = .completed
            if let currentPart = rhythmPart,
               let currentIndex = rhythmParts.firstIndex(where: { $0.id == currentPart.id }),
               currentIndex + 1 < rhythmParts.count {
                var nextPart = rhythmParts[currentIndex + 1]
                nextPart.status = StatusLesson.ready.rawValue
                rhythmUsecase.setOpenNextRhythmPart(
                    facebookId: user?.facebookId,
                    rhythmPart: nextPart
                )
            }
        } else {
            handleFailed()
        }
        rhythmPart?.score = accuracyScore
        rhythmUsecase.setRhythmScore(facebookId: user?.facebookId, rhythmPart: rhythmPart)
    }
    
    func handleFailed() {
        phase = .retry
        scrollOffset = 0
        userBeats.removeAll()
    }
}
