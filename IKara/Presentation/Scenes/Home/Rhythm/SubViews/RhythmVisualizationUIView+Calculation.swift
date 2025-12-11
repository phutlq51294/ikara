import UIKit

// MARK: - Calculation Extensions
extension RhythmVisualizationUIView {
    // Tính toán vị trí line dọc đầu measure
    func calculateLinePosition(for measureIndex: Int) -> CGFloat {
        var totalWidth: CGFloat = 0
        let endIndex = min(measureIndex, measures.count)
        for index in 0..<endIndex {
            let measure = measures[index]
            let mainBeatCount = measure.beats.filter { $0 == .beat || $0 == .rest }.count
            totalWidth += CGFloat(mainBeatCount) * (beatWidth + beatSpacing)
        }
        return baseOffset + totalWidth - 5.w
    }
    
    func findPrevMainBeatIndex(beats: [BeatType], from beatIndex: Int) -> Int? {
        for index in stride(from: beatIndex - 1, through: 0, by: -1) {
            if beats[index] == .beat || beats[index] == .rest {
                return index
            }
        }
        return nil
    }
    
    func findNextMainBeatIndex(beats: [BeatType], from beatIndex: Int) -> Int? {
        for index in (beatIndex + 1)..<beats.count {
            if beats[index] == .beat || beats[index] == .rest {
                return index
            }
        }
        return nil
    }
    
    func calculateGlobalMainIndices(
        measureIndex: Int,
        prevMainIndex: Int?,
        nextMainIndex: Int?,
        measures: [Measure]
    ) -> (prev: Int, next: Int) {
        func globalMainIndex(ofMeasure measureIdx: Int, localIndex: Int) -> Int {
            return countMainBeatsBefore(
                measureIndex: measureIdx,
                beatIndex: localIndex + 1,
                measures: measures
            ) - 1
        }
        
        if let prev = prevMainIndex, let next = nextMainIndex {
            let prevGlobal = globalMainIndex(ofMeasure: measureIndex, localIndex: prev)
            let nextGlobal = globalMainIndex(ofMeasure: measureIndex, localIndex: next)
            return (prevGlobal, nextGlobal)
        } else if let prev = prevMainIndex {
            let prevGlobal = globalMainIndex(ofMeasure: measureIndex, localIndex: prev)
            return (prevGlobal, prevGlobal + 1)
        } else if let next = nextMainIndex {
            let nextGlobal = globalMainIndex(ofMeasure: measureIndex, localIndex: next)
            return (nextGlobal - 1, nextGlobal)
        } else {
            return (0, 1)
        }
    }
    
    func calculateBeatSubRange(
        beats: [BeatType],
        prevMainIndex: Int?,
        nextMainIndex: Int?
    ) -> Range<Int> {
        if let prev = prevMainIndex, let next = nextMainIndex {
            return (prev + 1)..<next
        } else if let prev = prevMainIndex {
            return (prev + 1)..<beats.count
        } else if let next = nextMainIndex {
            return 0..<next
        } else {
            return 0..<beats.count
        }
    }
    
    func calculateBeatSubX(
        measureIndex: Int,
        beatIndex: Int,
        measures: [Measure]
    ) -> CGFloat {
        let beats = measures[measureIndex].beats
        let prevMainIndex = findPrevMainBeatIndex(beats: beats, from: beatIndex)
        let nextMainIndex = findNextMainBeatIndex(beats: beats, from: beatIndex)
        
        let globalIndices = calculateGlobalMainIndices(
            measureIndex: measureIndex,
            prevMainIndex: prevMainIndex,
            nextMainIndex: nextMainIndex,
            measures: measures
        )
        
        let mainStride = beatWidth + beatSpacing
        let prevLeft = baseOffset + CGFloat(globalIndices.prev) * mainStride
        let nextLeft = baseOffset + CGFloat(globalIndices.next) * mainStride
        let prevCenter = prevLeft + beatWidth / 2
        let nextCenter = nextLeft + beatWidth / 2
        
        let range = calculateBeatSubRange(
            beats: beats,
            prevMainIndex: prevMainIndex,
            nextMainIndex: nextMainIndex
        )
        
        let totalSub = range.filter { beats[$0] == .beatSub }.count
        let order = range
            .filter { $0 <= beatIndex && beats[$0] == .beatSub }
            .count
        
        guard totalSub > 0 else {
            let midCenter = (prevCenter + nextCenter) / 2
            return midCenter - beatWidth / 2
        }
        
        let segmentWidth = nextCenter - prevCenter
        let step = segmentWidth / CGFloat(totalSub + 1)
        let centerX = prevCenter + CGFloat(order) * step
        return centerX - beatWidth / 2
    }
    
    func countMainBeatsBefore(
        measureIndex: Int,
        beatIndex: Int,
        measures: [Measure]
    ) -> Int {
        var count = 0
        for measureIdx in 0..<measureIndex {
            count += measures[measureIdx].beats.filter { $0 == .beat || $0 == .rest }.count
        }
        let current = measures[measureIndex].beats[..<beatIndex]
            .filter { $0 == .beat || $0 == .rest }
            .count
        return count + current
    }
}

