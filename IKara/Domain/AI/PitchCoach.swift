
import Foundation

class PitchCoach {
    
    func analyzePitchAccuracy(
        userPitches: [Float],
        targetPitches: [Float],
        timestamps: [Double]
    ) -> PitchAnalysis {
        
        guard userPitches.count == targetPitches.count,
              !userPitches.isEmpty else {
            return .empty
        }
        
        let deviations = calculateDeviations(userPitches: userPitches, targetPitches: targetPitches)
        
        let accuracy = calculateAccuracy(deviations: deviations)
        
        let avgDeviation = deviations.reduce(0, +) / Float(deviations.count)
        let maxDeviation = deviations.map { abs($0) }.max() ?? 0
        
        let stability = calculatePitchStability(userPitches: userPitches)
        
        let pattern = detectDeviationPattern(deviations: deviations)
        
        let feedback = generateFeedback(
            accuracy: accuracy,
            avgDeviation: avgDeviation,
            pattern: pattern
        )
        
        return PitchAnalysis(
            accuracy: accuracy,
            avgDeviation: avgDeviation,
            maxDeviation: maxDeviation,
            pitchStability: stability,
            feedback: feedback,
            deviationPattern: pattern
        )
    }
    
    
    private func calculateDeviations(userPitches: [Float], targetPitches: [Float]) -> [Float] {
        var deviations: [Float] = []
        
        for (index, userPitch) in userPitches.enumerated() {
            let targetPitch = targetPitches[index]
            
            guard userPitch > 0, targetPitch > 0 else {
                continue
            }
            
            let deviation = 1200 * log2(userPitch / targetPitch)
            deviations.append(deviation)
        }
        
        return deviations
    }
    
    private func calculateAccuracy(deviations: [Float]) -> Float {
        guard !deviations.isEmpty else { return 0 }
        
        let accurateCount = deviations.filter { abs($0) < 50.0 }.count
        
        return Float(accurateCount) / Float(deviations.count) * 100.0
    }
    
    private func calculatePitchStability(userPitches: [Float]) -> Float {
        guard userPitches.count > 1 else { return 100 }
        
        var pitchChanges: [Float] = []
        for i in 1..<userPitches.count {
            let change = abs(userPitches[i] - userPitches[i-1])
            pitchChanges.append(change)
        }
        
        let avgChange = pitchChanges.reduce(0, +) / Float(pitchChanges.count)
        let variance = calculateVariance(values: pitchChanges, mean: avgChange)
        
        let stability = max(0, 100 - variance / 10)
        
        return stability
    }
    
    private func calculateVariance(values: [Float], mean: Float) -> Float {
        guard !values.isEmpty else { return 0 }
        
        let squaredDiffs = values.map { pow($0 - mean, 2) }
        let variance = squaredDiffs.reduce(0, +) / Float(values.count)
        
        return variance
    }
    
    private func detectDeviationPattern(deviations: [Float]) -> PitchAnalysis.DeviationPattern {
        guard !deviations.isEmpty else { return .accurate }
        
        let flatCount = deviations.filter { $0 < -20 }.count  // Hát thấp hơn 20 cents
        let sharpCount = deviations.filter { $0 > 20 }.count  // Hát cao hơn 20 cents
        let total = deviations.count
        
        if flatCount > total / 2 {
            return .tendToSingFlat
        } else if sharpCount > total / 2 {
            return .tendToSingSharp
        }
        
        let variance = calculateVariance(values: deviations, mean: deviations.reduce(0, +) / Float(total))
        if variance > 100 {
            return .unstable
        }
        
        return .accurate
    }
    
    private func generateFeedback(
        accuracy: Float,
        avgDeviation: Float,
        pattern: PitchAnalysis.DeviationPattern
    ) -> String {
        
        var feedback = ""
        
        switch accuracy {
        case 90...100:
            feedback = "🎉 Xuất sắc! Độ chính xác cao độ tuyệt vời!"
        case 75..<90:
            feedback = "👍 Tốt! Hầu hết các nốt đều chính xác."
        case 60..<75:
            feedback = "📈 Khá! Cần điều chỉnh cao độ một số nốt."
        case 40..<60:
            feedback = "💪 Cần luyện tập thêm để cải thiện độ chính xác."
        default:
            feedback = "🎯 Hãy tập trung nghe kỹ cao độ của từng nốt."
        }
        
        switch pattern {
        case .tendToSingFlat:
            feedback += "\n⚠️ Bạn thường hát thấp hơn. Hãy cố gắng hát cao hơn một chút."
        case .tendToSingSharp:
            feedback += "\n⚠️ Bạn thường hát cao hơn. Hãy hạ giọng xuống một chút."
        case .unstable:
            feedback += "\n📊 Giọng chưa ổn định. Luyện giữ nốt dài để cải thiện."
        case .accurate:
            break
        }
        
        return feedback
    }
    
    func generateSuggestions(analysis: PitchAnalysis) -> [ImprovementSuggestion] {
        var suggestions: [ImprovementSuggestion] = []
        
        if analysis.accuracy < 75 {
            suggestions.append(ImprovementSuggestion(
                issue: "Độ chính xác cao độ thấp (\(Int(analysis.accuracy))%)",
                explanation: "Nhiều nốt nhạc chưa đúng cao độ chuẩn",
                solution: "Luyện tập với bài tập Scale (âm giai) để cải thiện khả năng nghe và hát đúng cao độ",
                priority: .high,
                relatedExerciseId: 1  // Link to scale practice
            ))
        }
        
        switch analysis.deviationPattern {
        case .tendToSingFlat:
            suggestions.append(ImprovementSuggestion(
                issue: "Thường hát thấp hơn (trung bình \(Int(abs(analysis.avgDeviation))) cents)",
                explanation: "Bạn có xu hướng hát ở cao độ thấp hơn so với nốt chuẩn",
                solution: "Hãy cố gắng hát cao hơn một chút. Tưởng tượng nốt nhạc ở vị trí cao hơn trong đầu",
                priority: .high,
                relatedExerciseId: 2
            ))
            
        case .tendToSingSharp:
            suggestions.append(ImprovementSuggestion(
                issue: "Thường hát cao hơn (trung bình \(Int(analysis.avgDeviation)) cents)",
                explanation: "Bạn có xu hướng hát ở cao độ cao hơn so với nốt chuẩn",
                solution: "Hãy thư giãn thanh quản và hát ở vị trí thấp hơn một chút",
                priority: .high,
                relatedExerciseId: 3
            ))
            
        case .unstable:
            suggestions.append(ImprovementSuggestion(
                issue: "Giọng hát chưa ổn định",
                explanation: "Cao độ dao động nhiều trong khi hát",
                solution: "Luyện giữ nốt dài với âm lượng đều để cải thiện độ ổn định",
                priority: .medium,
                relatedExerciseId: 7  // Link to sustained note practice
            ))
            
        case .accurate:
            break
        }
        
        if analysis.pitchStability < 70 {
            suggestions.append(ImprovementSuggestion(
                issue: "Độ ổn định cao độ thấp (\(Int(analysis.pitchStability))%)",
                explanation: "Giọng hát bị rung lắc hoặc không ổn định",
                solution: "Tập thở đúng cách và giữ cơ thanh quản thư giãn khi hát",
                priority: .medium,
                relatedExerciseId: nil
            ))
        }
        
        return suggestions
    }
}