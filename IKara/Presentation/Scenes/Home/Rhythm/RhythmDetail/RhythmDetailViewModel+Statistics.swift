//
//  RhythmDetailViewModel+Statistics.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Foundation

// MARK: - Statistics Extension
extension RhythmDetailViewModel {
    // Cập nhật thống kê khi evaluateUserBeat được gọi
    func updateStatistics(for accuracy: BeatAccuracy) {
        switch accuracy {
        case .perfect:
            perfectCount += 1
        case .late:
            lateCount += 1
        case .early:
            earlyCount += 1
        case .missed:
            break
        }
    }
    
    // Cập nhật missedCount khi có beat bị miss
    func updateMissedCount() {
        missedCount = checkedMissedBeats.count
        updateAccuracyScore(for: .missed)
    }
    
    func updateAccuracyScore(for accuracy: BeatAccuracy) {
        let maxRawScore = Double(perfectCount + lateCount + earlyCount + missedCount)
        guard maxRawScore > 0 else {
            accuracyScore = 0
            return
        }
        let normalized = Double(perfectCount) / maxRawScore
        accuracyScore = Int(normalized * 100.0)
    }
    
    func formattedEvaluationMessage(
        for result: BeatEvaluationResult
    ) -> String {
        if result.beatAccuracy == .perfect {
            consecutivePerfectCount += 1
            if consecutivePerfectCount > 1 {
                return "\(result.message) x\(consecutivePerfectCount)"
            } else {
                return result.message
            }
        } else {
            resetPerfectCombo()
            return result.message
        }
    }
    
    func resetPerfectCombo() {
        consecutivePerfectCount = 0
    }
}
