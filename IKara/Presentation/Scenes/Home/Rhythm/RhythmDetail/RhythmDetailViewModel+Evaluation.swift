//
//  RhythmViewModel+Evaluation.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Foundation

// MARK: - BeatEvaluationResult
struct BeatEvaluationResult {
    let beatAccuracy: BeatAccuracy
    let message: String
    let adjustedOffset: CGFloat?
}

// MARK: - Evaluation Extension
extension RhythmDetailViewModel {
    func evaluateUserBeat(
        _ userBeat: UserBeat,
        userBeatIndex: Int = -1
    ) -> BeatEvaluationResult {
        let userBeatPosition = userBeat.offset
        let userBeatWidth: CGFloat = beatWidth
        let userBeatEndPosition = userBeatPosition + userBeatWidth
        let allBeatsPositions = calculateAllBeatsPositions()
        
        let nextBeat = findNextBeatForEvaluation(
            from: userBeatPosition,
            in: allBeatsPositions
        )
        
        guard let (nextIndex, nextPosition) = nextBeat else {
            print("[evaluateUserBeat] No beat found")
            return BeatEvaluationResult(
                beatAccuracy: .late,
                message: Localization.rhythmLate.localizedString,
                adjustedOffset: nil
            )
        }
        
        let prevIndex = nextIndex - 1
        guard prevIndex >= 0 else {
            return evaluateBeatWithoutPrevious(
                userBeatEnd: userBeatEndPosition,
                nextBeatPosition: nextPosition
            )
        }
        
        let prevBeatPosition = allBeatsPositions[prevIndex]
        return evaluateBeatWithPrevious(
            userBeatPosition: userBeatPosition,
            userBeatEndPosition: userBeatEndPosition,
            prevBeatPosition: prevBeatPosition,
            nextBeatPosition: nextPosition,
            prevIndex: prevIndex
        )
    }
    
    private func findNextBeatForEvaluation(
        from position: CGFloat,
        in beatsPositions: [CGFloat]
    ) -> (index: Int, position: CGFloat)? {
        if let found = findNextBeat(from: position, in: beatsPositions) {
            return found
        }
        return findLastPlayableBeat(in: beatsPositions)
    }
    
    private func evaluateBeatWithPrevious(
        userBeatPosition: CGFloat,
        userBeatEndPosition: CGFloat,
        prevBeatPosition: CGFloat,
        nextBeatPosition: CGFloat,
        prevIndex: Int
    ) -> BeatEvaluationResult {
        let prevBeatEndPosition = prevBeatPosition + beatWidth
        let midPoint = calculateMidPoint(
            prev: prevBeatPosition,
            next: nextBeatPosition
        )
        
        // Kiểm tra xem userBeat có đè lên nextBeat không
        if userBeatEndPosition > nextBeatPosition {
            return evaluateOverlappingNextBeat(
                userBeatPosition: userBeatPosition,
                nextBeatPosition: nextBeatPosition
            )
        }
        
        // Kiểm tra xem userBeat có đè lên prevBeat không
        let isOverlappingPrevBeat = userBeatPosition < prevBeatEndPosition && userBeatEndPosition > prevBeatPosition
        
        if isOverlappingPrevBeat {
            return evaluateOverlappingPrevBeat(
                userBeatPosition: userBeatPosition,
                prevBeatPosition: prevBeatPosition,
                prevIndex: prevIndex
            )
        }
        
        // Nếu userBeat không đè lên beat nào, so sánh với midPoint
        return evaluateBeatWithMidPoint(
            userBeatPosition: userBeatPosition,
            midPoint: midPoint
        )
    }
    
    private func evaluateOverlappingNextBeat(
        userBeatPosition: CGFloat,
        nextBeatPosition: CGFloat
    ) -> BeatEvaluationResult {
        let distanceFromNextBeat = abs(userBeatPosition - nextBeatPosition)
        let tolerance = beatWidth * 0.3
        
        if distanceFromNextBeat <= tolerance {
            return BeatEvaluationResult(
                beatAccuracy: .perfect,
                message: Localization.rhythmPerfect.localizedString,
                adjustedOffset: nextBeatPosition
            )
        }
        
        if userBeatPosition < nextBeatPosition {
            return BeatEvaluationResult(
                beatAccuracy: .early,
                message: Localization.rhythmEarly.localizedString,
                adjustedOffset: nil
            )
        } else {
            return BeatEvaluationResult(
                beatAccuracy: .late,
                message: Localization.rhythmLate.localizedString,
                adjustedOffset: nil
            )
        }
    }
    
    private func evaluateOverlappingPrevBeat(
        userBeatPosition: CGFloat,
        prevBeatPosition: CGFloat,
        prevIndex: Int
    ) -> BeatEvaluationResult {
        let prevBeatType = getBeatType(at: prevIndex)
        let isPrevBeatPlayable = prevBeatType == .beat || prevBeatType == .beatSub
        let distanceFromPrevBeat = abs(userBeatPosition - prevBeatPosition)
        let tolerance = beatWidth * 0.3
        
        if distanceFromPrevBeat <= tolerance && isPrevBeatPlayable {
            return BeatEvaluationResult(
                beatAccuracy: .perfect,
                message: Localization.rhythmPerfect.localizedString,
                adjustedOffset: prevBeatPosition
            )
        }
        
        if userBeatPosition < prevBeatPosition {
            return BeatEvaluationResult(
                beatAccuracy: .early,
                message: Localization.rhythmEarly.localizedString,
                adjustedOffset: nil
            )
        } else {
            return BeatEvaluationResult(
                beatAccuracy: .late,
                message: Localization.rhythmLate.localizedString,
                adjustedOffset: nil
            )
        }
    }
    
    private func evaluateBeatWithMidPoint(
        userBeatPosition: CGFloat,
        midPoint: CGFloat
    ) -> BeatEvaluationResult {
        if userBeatPosition < midPoint {
            return BeatEvaluationResult(
                beatAccuracy: .early,
                message: Localization.rhythmEarly.localizedString,
                adjustedOffset: nil
            )
        } else {
            return BeatEvaluationResult(
                beatAccuracy: .late,
                message: Localization.rhythmMissed.localizedString,
                adjustedOffset: nil
            )
        }
    }
    
    func findNextBeat(
        from position: CGFloat,
        in beatsPositions: [CGFloat]
    ) -> (index: Int, position: CGFloat)? {
        guard let foundIndex = beatsPositions.firstIndex(where: { $0 > position }) else {
            return nil
        }
        return (foundIndex, beatsPositions[foundIndex])
    }
    
    // Tìm beat gần nhất với vị trí offset (có thể là beat trước hoặc sau)
    func findNearestBeatToPosition(
        _ position: CGFloat,
        in beatsPositions: [CGFloat]
    ) -> (index: Int, position: CGFloat)? {
        guard !beatsPositions.isEmpty else {
            return nil
        }
        
        var nearestIndex: Int?
        var nearestDistance: CGFloat = CGFloat.greatestFiniteMagnitude
        
        for (index, beatPosition) in beatsPositions.enumerated() {
            let distance = abs(beatPosition - position)
            if distance < nearestDistance {
                nearestDistance = distance
                nearestIndex = index
            }
        }
        
        guard let index = nearestIndex else {
            return nil
        }
        
        return (index, beatsPositions[index])
    }
    
    // Tìm beat cuối cùng có thể đánh được (beat hoặc beatSub, không phải rest)
    func findLastPlayableBeat(
        in beatsPositions: [CGFloat]
    ) -> (index: Int, position: CGFloat)? {
        guard !beatsPositions.isEmpty else {
            return nil
        }
        
        // Tìm từ cuối lên để tìm beat cuối cùng có thể đánh
        for index in stride(from: beatsPositions.count - 1, through: 0, by: -1) {
            if let beatType = getBeatType(at: index),
               beatType == .beat || beatType == .beatSub {
                return (index, beatsPositions[index])
            }
        }
        
        return nil
    }
    
    private func evaluateBeatWithoutPrevious(
        userBeatEnd: CGFloat,
        nextBeatPosition: CGFloat
    ) -> BeatEvaluationResult {
        // Cần userBeatPosition để tính khoảng cách chính xác
        // Nhưng function này chỉ nhận userBeatEnd, nên cần tính lại
        let userBeatPosition = userBeatEnd - beatWidth
        
        if userBeatEnd > nextBeatPosition {
            // Tính khoảng cách giữa userBeat.offset và nextBeatPosition
            let distanceFromNextBeat = abs(userBeatPosition - nextBeatPosition)
            // Perfect nếu khoảng cách <= 30% của beatWidth
            let tolerance = beatWidth * 0.3
            if distanceFromNextBeat <= tolerance {
                // Vẽ đúng với vị trí của beat
                return BeatEvaluationResult(
                    beatAccuracy: .perfect,
                    message: Localization.rhythmPerfect.localizedString,
                    adjustedOffset: nextBeatPosition
                )
            }
            // Nếu overlap nhưng không perfect, kiểm tra early/late
            if userBeatPosition < nextBeatPosition {
                return BeatEvaluationResult(
                    beatAccuracy: .early,
                    message: Localization.rhythmEarly.localizedString,
                    adjustedOffset: nil
                )
            } else {
                return BeatEvaluationResult(
                    beatAccuracy: .late,
                    message: Localization.rhythmLate.localizedString,
                    adjustedOffset: nil
                )
            }
        }
        return BeatEvaluationResult(
            beatAccuracy: .early,
            message: Localization.rhythmEarly.localizedString,
            adjustedOffset: nil
        )
    }
    
    func calculateMidPoint(prev: CGFloat, next: CGFloat) -> CGFloat {
        let beatDistance = next - prev
        return prev + beatDistance / 2
    }
}
