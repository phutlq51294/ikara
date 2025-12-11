//
//  VocalAnalysis.swift
//  IKara
//
//  Created by AI Vocal Coach on 11/12/2024.
//

import Foundation

// MARK: - Main Analysis Result
struct VocalAnalysis {
    let overallScore: Float           // 0-100
    let pitchAnalysis: PitchAnalysis
    let rhythmAnalysis: RhythmAnalysis?
    let breathAnalysis: BreathAnalysis?
    let vibratoAnalysis: VibratoAnalysis?
    let suggestions: [ImprovementSuggestion]
    let timestamp: Date
    
    var scoreRating: ScoreRating {
        switch overallScore {
        case 90...100: return .excellent
        case 75..<90: return .good
        case 60..<75: return .average
        case 40..<60: return .needsWork
        default: return .beginner
        }
    }
}

enum ScoreRating: String {
    case excellent = "Xuất sắc"
    case good = "Tốt"
    case average = "Trung bình"
    case needsWork = "Cần cải thiện"
    case beginner = "Mới bắt đầu"
    
    var emoji: String {
        switch self {
        case .excellent: return "🌟"
        case .good: return "👍"
        case .average: return "📈"
        case .needsWork: return "💪"
        case .beginner: return "🎯"
        }
    }
}

// MARK: - Pitch Analysis
struct PitchAnalysis {
    let accuracy: Float               // % notes sung correctly (0-100)
    let avgDeviation: Float           // Average cents deviation
    let maxDeviation: Float           // Max cents deviation
    let pitchStability: Float         // How stable the pitch is (0-100)
    let feedback: String
    let deviationPattern: DeviationPattern
    
    enum DeviationPattern {
        case tendToSingFlat           // Thường hát thấp
        case tendToSingSharp          // Thường hát cao
        case unstable                 // Không ổn định
        case accurate                 // Chính xác
    }
}

// MARK: - Rhythm Analysis
struct RhythmAnalysis {
    let accuracy: Float               // % beats hit correctly
    let earlyCount: Int               // Number of early hits
    let lateCount: Int                // Number of late hits
    let perfectCount: Int             // Number of perfect hits
    let avgTiming: Double             // Average timing offset (ms)
    let feedback: String
    let timingPattern: TimingPattern
    
    enum TimingPattern {
        case tendToBeEarly            // Thường đánh sớm
        case tendToBeLate             // Thường đánh trễ
        case inconsistent             // Không đều
        case accurate                 // Chính xác
    }
}

// MARK: - Breath Analysis
struct BreathAnalysis {
    let stability: Float              // Volume stability (0-100)
    let sustainedDuration: Double     // How long breath was sustained
    let fadeOutQuality: Float         // Quality of fade out (0-100)
    let overallScore: Float           // Overall breath control score
    let feedback: String
}

// MARK: - Vibrato Analysis
struct VibratoAnalysis {
    let detected: Bool                // Was vibrato detected?
    let frequency: Float              // Vibrato frequency (Hz)
    let amplitude: Float              // Vibrato amplitude (cents)
    let quality: VibratoQuality
    let feedback: String
    
    enum VibratoQuality {
        case excellent                // 20-50 cents, 5-7Hz
        case good                     // Acceptable range
        case needsWork               // Too much/little
        case none                     // No vibrato detected
        
        var description: String {
            switch self {
            case .excellent: return "Tuyệt vời"
            case .good: return "Tốt"
            case .needsWork: return "Cần cải thiện"
            case .none: return "Chưa phát hiện"
            }
        }
    }
}

// MARK: - Improvement Suggestion
struct ImprovementSuggestion {
    let issue: String                 // What's the problem
    let explanation: String           // Why it's a problem
    let solution: String              // How to fix it
    let priority: Priority
    let relatedExerciseId: Int?       // Suggested practice exercise
    
    enum Priority: Int {
        case high = 3
        case medium = 2
        case low = 1
        
        var emoji: String {
            switch self {
            case .high: return "🔴"
            case .medium: return "🟡"
            case .low: return "🟢"
            }
        }
    }
}

// MARK: - Helper Extensions
extension VocalAnalysis {
    static var empty: VocalAnalysis {
        VocalAnalysis(
            overallScore: 0,
            pitchAnalysis: .empty,
            rhythmAnalysis: nil,
            breathAnalysis: nil,
            vibratoAnalysis: nil,
            suggestions: [],
            timestamp: Date()
        )
    }
}

extension PitchAnalysis {
    static var empty: PitchAnalysis {
        PitchAnalysis(
            accuracy: 0,
            avgDeviation: 0,
            maxDeviation: 0,
            pitchStability: 0,
            feedback: "",
            deviationPattern: .accurate
        )
    }
}