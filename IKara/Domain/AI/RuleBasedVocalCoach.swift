
import Foundation

class RuleBasedVocalCoach {
    
    private let pitchCoach = PitchCoach()
    private let vibratoDetector = VibratoDetector()
    
    func analyzePerformance(
        userPitches: [Float],
        targetPitches: [Float],
        timestamps: [Double],
        analyzeVibrato: Bool = true
    ) -> VocalAnalysis {
        
        let pitchAnalysis = pitchCoach.analyzePitchAccuracy(
            userPitches: userPitches,
            targetPitches: targetPitches,
            timestamps: timestamps
        )
        
        var vibratoAnalysis: VibratoAnalysis?
        if analyzeVibrato && userPitches.count >= 20 {
            vibratoAnalysis = vibratoDetector.detectVibrato(pitchHistory: userPitches)
        }
        
        let overallScore = calculateOverallScore(
            pitchAnalysis: pitchAnalysis,
            vibratoAnalysis: vibratoAnalysis
        )
        
        let suggestions = generateAllSuggestions(
            pitchAnalysis: pitchAnalysis,
            vibratoAnalysis: vibratoAnalysis
        )
        
        return VocalAnalysis(
            overallScore: overallScore,
            pitchAnalysis: pitchAnalysis,
            rhythmAnalysis: nil,
            breathAnalysis: nil,
            vibratoAnalysis: vibratoAnalysis,
            suggestions: suggestions,
            timestamp: Date()
        )
    }
    
    func provideRealTimeFeedback(
        currentPitch: Float,
        targetPitch: Float
    ) -> RealTimeFeedback {
        
        guard currentPitch > 0, targetPitch > 0 else {
            return RealTimeFeedback(
                isOnPitch: false,
                pitchDifference: 0,
                suggestion: "Đang chờ phát hiện giọng hát...",
                feedbackType: .neutral
            )
        }
        
        let deviation = 1200 * log2(currentPitch / targetPitch)
        let isOnPitch = abs(deviation) < 50.0  // Within 50 cents
        
        let (suggestion, feedbackType) = generateRealTimeSuggestion(deviation: deviation)
        
        return RealTimeFeedback(
            isOnPitch: isOnPitch,
            pitchDifference: deviation,
            suggestion: suggestion,
            feedbackType: feedbackType
        )
    }
    
    
    private func calculateOverallScore(
        pitchAnalysis: PitchAnalysis,
        vibratoAnalysis: VibratoAnalysis?
    ) -> Float {
        
        var score = pitchAnalysis.accuracy * 0.7
        
        score += pitchAnalysis.pitchStability * 0.2
        
        if let vibrato = vibratoAnalysis, vibrato.detected {
            let vibratoScore: Float
            switch vibrato.quality {
            case .excellent:
                vibratoScore = 100
            case .good:
                vibratoScore = 80
            case .needsWork:
                vibratoScore = 60
            case .none:
                vibratoScore = 0
            }
            score += vibratoScore * 0.1
        }
        
        return min(100, max(0, score))
    }
    
    private func generateAllSuggestions(
        pitchAnalysis: PitchAnalysis,
        vibratoAnalysis: VibratoAnalysis?
    ) -> [ImprovementSuggestion] {
        
        var allSuggestions: [ImprovementSuggestion] = []
        
        let pitchSuggestions = pitchCoach.generateSuggestions(analysis: pitchAnalysis)
        allSuggestions.append(contentsOf: pitchSuggestions)
        
        if let vibrato = vibratoAnalysis {
            let vibratoSuggestions = vibratoDetector.generateSuggestions(analysis: vibrato)
            allSuggestions.append(contentsOf: vibratoSuggestions)
        }
        
        allSuggestions.sort { $0.priority.rawValue > $1.priority.rawValue }
        
        return Array(allSuggestions.prefix(5))
    }
    
    private func generateRealTimeSuggestion(deviation: Float) -> (String, FeedbackType) {
        let absDev = abs(deviation)
        
        switch absDev {
        case 0..<25:
            return ("✅ Hoàn hảo!", .excellent)
            
        case 25..<50:
            if deviation > 0 {
                return ("🎵 Hơi cao, hạ xuống chút", .good)
            } else {
                return ("🎵 Hơi thấp, lên cao chút", .good)
            }
            
        case 50..<100:
            if deviation > 0 {
                return ("⚠️ Hát cao quá, hạ giọng xuống", .warning)
            } else {
                return ("⚠️ Hát thấp quá, nâng giọng lên", .warning)
            }
            
        default:
            if deviation > 0 {
                return ("❌ Quá cao! Hạ xuống nhiều hơn", .error)
            } else {
                return ("❌ Quá thấp! Nâng lên nhiều hơn", .error)
            }
        }
    }
}

struct RealTimeFeedback {
    let isOnPitch: Bool
    let pitchDifference: Float    // in cents
    let suggestion: String
    let feedbackType: FeedbackType
    
    enum FeedbackType {
        case excellent   // Green
        case good        // Light green
        case warning     // Yellow
        case error       // Red
        case neutral     // Gray
        
        var color: String {
            switch self {
            case .excellent: return "green"
            case .good: return "lightGreen"
            case .warning: return "yellow"
            case .error: return "red"
            case .neutral: return "gray"
            }
        }
    }
}

extension RuleBasedVocalCoach {
    
    func quickAnalyze(
        userPitches: [Float],
        targetPitches: [Float]
    ) -> VocalAnalysis {
        let timestamps = userPitches.enumerated().map { Double($0.offset) * 0.1 }
        return analyzePerformance(
            userPitches: userPitches,
            targetPitches: targetPitches,
            timestamps: timestamps,
            analyzeVibrato: false
        )
    }
    
    func fullAnalyze(
        userPitches: [Float],
        targetPitches: [Float]
    ) -> VocalAnalysis {
        let timestamps = userPitches.enumerated().map { Double($0.offset) * 0.1 }
        return analyzePerformance(
            userPitches: userPitches,
            targetPitches: targetPitches,
            timestamps: timestamps,
            analyzeVibrato: true
        )
    }
}