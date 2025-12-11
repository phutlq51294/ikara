//
//  RhythmDetailViewModel+BeatPosition.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Foundation

// MARK: - Beat Position Calculation Extension
extension RhythmDetailViewModel {
    private struct BeatInfo {
        let type: BeatType
        var mainIndex: Int?   // index của beat/rest trong timeline chính
    }
    
    private struct BeatSubPositionContext {
        let positions: [CGFloat]
        let beatInfos: [BeatInfo]
        let beatVisualWidth: CGFloat
        let slotWidth: CGFloat
    }
    
    func calculateAllBeatsPositions() -> [CGFloat] {
        let beatVisualWidth: CGFloat = beatWidth
        let slotWidth: CGFloat = beatVisualWidth + beatSpacing
        
        // 1. Build danh sách beat với mainIndex cho beat/rest
        var beatInfos: [BeatInfo] = []
        var mainIndex = 0
        
        for measure in measures {
            for beat in measure.beats {
                if beat == .beat || beat == .rest {
                    beatInfos.append(BeatInfo(type: beat, mainIndex: mainIndex))
                    mainIndex += 1
                } else {
                    beatInfos.append(BeatInfo(type: beat, mainIndex: nil)) // beatSub
                }
            }
        }
        
        // 2. Tính vị trí LEFT cho beat chính: mainIndex * slotWidth
        var positions = Array(repeating: CGFloat(0), count: beatInfos.count)
        
        for beatIndex in 0..<beatInfos.count {
            if let mainIdx = beatInfos[beatIndex].mainIndex {
                positions[beatIndex] = CGFloat(mainIdx) * slotWidth
            }
        }
        
        // 3. Tính vị trí cho beatSub: chia đều giữa prev & next beat chính
        for beatIndex in 0..<beatInfos.count where beatInfos[beatIndex].type == .beatSub {
            let prevInfoIndex = findPreviousMainBeat(
                from: beatIndex,
                in: beatInfos
            )
            let nextInfoIndex = findNextMainBeat(
                from: beatIndex,
                in: beatInfos
            )
            
            let context = BeatSubPositionContext(
                positions: positions,
                beatInfos: beatInfos,
                beatVisualWidth: beatVisualWidth,
                slotWidth: slotWidth
            )
            positions[beatIndex] = calculateBeatSubPosition(
                beatIndex: beatIndex,
                prevInfoIndex: prevInfoIndex,
                nextInfoIndex: nextInfoIndex,
                context: context
            )
        }
        
        return positions
    }
    
    private func findPreviousMainBeat(
        from index: Int,
        in beatInfos: [BeatInfo]
    ) -> Int? {
        for searchIndex in stride(from: index - 1, through: 0, by: -1) where beatInfos[searchIndex].mainIndex != nil {
            return searchIndex
        }
        return nil
    }
    
    private func findNextMainBeat(
        from index: Int,
        in beatInfos: [BeatInfo]
    ) -> Int? {
        for searchIndex in (index + 1)..<beatInfos.count where beatInfos[searchIndex].mainIndex != nil {
            return searchIndex
        }
        return nil
    }
    
    private func calculateBeatSubPosition(
        beatIndex: Int,
        prevInfoIndex: Int?,
        nextInfoIndex: Int?,
        context: BeatSubPositionContext
    ) -> CGFloat {
        if let prevIdx = prevInfoIndex, let nextIdx = nextInfoIndex {
            let prevPos = context.positions[prevIdx]
            let nextPos = context.positions[nextIdx]
            
            let subIndices = findBeatSubIndices(
                from: prevIdx + 1,
                to: nextIdx,
                in: context.beatInfos
            )
            
            if subIndices.isEmpty {
                return (prevPos + nextPos) / 2
            } else {
                let totalSub = subIndices.count
                let order = (subIndices.firstIndex(of: beatIndex) ?? 0) + 1
                let step = (nextPos - prevPos) / CGFloat(totalSub + 1)
                let center = prevPos + CGFloat(order) * step
                return center - context.beatVisualWidth / 2
            }
        } else if let prevIdx = prevInfoIndex {
            let prevPos = context.positions[prevIdx]
            let center = prevPos + context.slotWidth / 2
            return center - context.beatVisualWidth / 2
        } else if let nextIdx = nextInfoIndex {
            let nextPos = context.positions[nextIdx]
            let center = nextPos - context.slotWidth / 2
            return center - context.beatVisualWidth / 2
        } else {
            return 0
        }
    }
    
    private func findBeatSubIndices(
        from startIndex: Int,
        to endIndex: Int,
        in beatInfos: [BeatInfo]
    ) -> [Int] {
        var subIndices: [Int] = []
        for searchIndex in startIndex..<endIndex where beatInfos[searchIndex].type == .beatSub {
            subIndices.append(searchIndex)
        }
        return subIndices
    }
}
