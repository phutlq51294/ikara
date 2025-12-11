//
//  RhythmDetailViewModel+BeatValidation.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Foundation

// MARK: - Beat Validation Extension
extension RhythmDetailViewModel {
    private struct BeatCombinationContext {
        let prevIndex: Int
        let nextPosition: CGFloat
        let userBeatEndPosition: CGFloat
        let allBeatsPositions: [CGFloat]
    }
    
    // Kiểm tra xem có thể thêm userBeat tại vị trí này không
    func canAddUserBeat(at offset: CGFloat) -> Bool {
        // Kiểm tra nếu userBeat sau trùng offset thì không add vào
        if userBeats.contains(where: { abs($0.offset - offset) < 0.1 }) {
            return false
        }
        
        let userBeatWidth: CGFloat = beatWidth
        let userBeatEndPosition = offset + userBeatWidth
        let allBeatsPositions = calculateAllBeatsPositions()
        
        // 🔹 Tính vị trí beat cuối cùng (không có baseOffset, cùng hệ tọa độ với offset)
        let lastBeatPosition = calculateLastBeatPosition()
        let beatSlotWidth: CGFloat = beatWidth + beatSpacing
        let lastBeatEndPosition = lastBeatPosition + beatSlotWidth
        
        // 🔹 Kiểm tra nếu userBeat (offset hoặc userBeatEndPosition) ở sau beat cuối cùng
        if offset >= lastBeatEndPosition || userBeatEndPosition > lastBeatEndPosition {
            // Không cho phép thêm userBeat sau beat cuối cùng
            return false
        }
        
        // Kiểm tra beat tại vị trí hiện tại
        if let result = checkCurrentBeatPosition(
            offset: offset,
            userBeatEndPosition: userBeatEndPosition,
            allBeatsPositions: allBeatsPositions
        ) {
            return result
        }
        
        // Tìm và kiểm tra nextBeat
        return checkNextBeatPosition(
            offset: offset,
            userBeatEndPosition: userBeatEndPosition,
            allBeatsPositions: allBeatsPositions
        )
    }
    
    private func checkCurrentBeatPosition(
        offset: CGFloat,
        userBeatEndPosition: CGFloat,
        allBeatsPositions: [CGFloat]
    ) -> Bool? {
        let beatSlotWidth: CGFloat = beatWidth + beatSpacing
        let currentBeat = findNearestBeatToPosition(offset, in: allBeatsPositions)
        
        guard let (currentIndex, currentPosition) = currentBeat else {
            return nil
        }
        
        let beatSlotEnd = currentPosition + beatSlotWidth
        guard offset >= currentPosition && offset < beatSlotEnd else {
            return nil
        }
        
        guard let currentBeatType = getBeatType(at: currentIndex) else {
            return nil
        }
        
        if currentBeatType == .rest {
            resetPerfectCombo()
            showEvaluationMessage(Localization.rhythmRest.localizedString)
            return false
        }
        
        if currentBeatType == .beat || currentBeatType == .beatSub {
            return true
        }
        
        return nil
    }
    
    private func checkNextBeatPosition(
        offset: CGFloat,
        userBeatEndPosition: CGFloat,
        allBeatsPositions: [CGFloat]
    ) -> Bool {
        let nextBeat: (index: Int, position: CGFloat)?
        let isLastBeat: Bool
        
        if let found = findNextBeat(from: offset, in: allBeatsPositions) {
            nextBeat = found
            isLastBeat = false
        } else {
            nextBeat = findLastPlayableBeat(in: allBeatsPositions)
            isLastBeat = true
        }
        
        guard let (nextIndex, nextPosition) = nextBeat,
              let nextBeatType = getBeatType(at: nextIndex) else {
            return false
        }
        
        // 🔹 Nếu là beat cuối cùng, kiểm tra xem userBeat có vượt quá beat cuối cùng không
        if isLastBeat {
            let lastBeatPosition = calculateLastBeatPosition()
            let beatSlotWidth: CGFloat = beatWidth + beatSpacing
            let lastBeatEndPosition = lastBeatPosition + beatSlotWidth
            
            // Chỉ cho phép nếu userBeatEndPosition không vượt quá beat cuối cùng
            if userBeatEndPosition > lastBeatEndPosition {
                return false
            }
            return true
        }
        
        if nextBeatType == .rest {
            resetPerfectCombo()
            showEvaluationMessage(Localization.rhythmRest.localizedString)
            return false
        }
        
        let prevIndex = nextIndex - 1
        guard prevIndex >= 0 else {
            return nextBeatType == .beat || nextBeatType == .beatSub
        }
        
        guard let prevBeatType = getBeatType(at: prevIndex) else {
            return false
        }
        
        let context = BeatCombinationContext(
            prevIndex: prevIndex,
            nextPosition: nextPosition,
            userBeatEndPosition: userBeatEndPosition,
            allBeatsPositions: allBeatsPositions
        )
        return checkBeatCombination(
            prevBeatType: prevBeatType,
            nextBeatType: nextBeatType,
            context: context
        )
    }
    
    private func checkBeatCombination(
        prevBeatType: BeatType,
        nextBeatType: BeatType,
        context: BeatCombinationContext
    ) -> Bool {
        let prevBeatPosition = context.allBeatsPositions[context.prevIndex]
        let midPoint = calculateMidPoint(
            prev: prevBeatPosition,
            next: context.nextPosition
        )
        
        if prevBeatType == .rest && context.userBeatEndPosition <= midPoint {
            resetPerfectCombo()
            showEvaluationMessage(Localization.rhythmRest.localizedString)
            return false
        }
        
        switch (prevBeatType, nextBeatType) {
        case (.rest, .beat), (.rest, .beatSub):
            return context.userBeatEndPosition > midPoint
        case (.beat, .beat), (.beat, .beatSub), (.beatSub, .beat), (.beatSub, .beatSub):
            return true
        default:
            return false
        }
    }
    
    // 🔹 Tính vị trí beat cuối cùng (không có baseOffset, cùng hệ tọa độ với offset/scrollOffset)
    private func calculateLastBeatPosition() -> CGFloat {
        // Tính số beat chính (beat + rest) trong tất cả measures
        var mainBeatCount = 0
        for measure in measures {
            mainBeatCount += measure.beats.filter { $0 == .beat || $0 == .rest }.count
        }
        
        guard mainBeatCount > 0 else {
            return 0
        }
        
        let beatSlotWidth: CGFloat = beatWidth + beatSpacing
        // Vị trí beat chính cuối cùng (index bắt đầu từ 0, nên lastIndex = mainBeatCount - 1)
        let lastMainBeatIndex = mainBeatCount - 1
        let lastMainBeatPosition = CGFloat(lastMainBeatIndex) * beatSlotWidth
        
        // Kiểm tra xem có beatSub sau beat chính cuối cùng không
        let allBeatsPositions = calculateAllBeatsPositions()
        if let lastPosition = allBeatsPositions.last, lastPosition > lastMainBeatPosition {
            // Có beatSub sau beat chính cuối cùng, dùng vị trí beatSub
            return lastPosition
        }
        
        // Không có beatSub, dùng vị trí beat chính cuối cùng
        return lastMainBeatPosition
    }
}
