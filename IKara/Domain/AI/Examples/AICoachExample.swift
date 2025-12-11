
import Foundation

class BasicAICoachExample {
    
    func example() {
        let coach = RuleBasedVocalCoach()
        
        let userPitches: [Float] = [
            258.0, 259.0, 260.0, 258.5, 259.5,  // Hát thấp hơn một chút
            261.0, 260.5, 259.0, 260.0, 261.5
        ]
        
        let targetPitches: [Float] = Array(repeating: 261.63, count: 10)
        
        let analysis = coach.quickAnalyze(
            userPitches: userPitches,
            targetPitches: targetPitches
        )
        
        print("📊 Analysis Results:")
        print("   Overall Score: \(Int(analysis.overallScore))")
        print("   Pitch Accuracy: \(Int(analysis.pitchAnalysis.accuracy))%")
        print("   Feedback: \(analysis.pitchAnalysis.feedback)")
        
        print("\n💡 Suggestions:")
        for suggestion in analysis.suggestions {
            print("   \(suggestion.priority.emoji) \(suggestion.issue)")
            print("      → \(suggestion.solution)")
        }
    }
}

class FullAnalysisExample {
    
    func example() {
        let coach = RuleBasedVocalCoach()
        
        var userPitches: [Float] = []
        let baseFreq: Float = 440.0  // A4
        
        for i in 0..<100 {
            let time = Double(i) * 0.01  // 10ms intervals
            let vibrato = sin(time * 6.0 * 2.0 * .pi) * 30.0  // 6Hz
            let frequency = baseFreq * pow(2.0, vibrato / 1200.0)  // Convert cents to Hz
            userPitches.append(frequency)
        }
        
        let targetPitches: [Float] = Array(repeating: 440.0, count: 100)
        
        let analysis = coach.fullAnalyze(
            userPitches: userPitches,
            targetPitches: targetPitches
        )
        
        print("📊 Full Analysis Results:")
        print("   Overall Score: \(Int(analysis.overallScore))")
        print("   Pitch Accuracy: \(Int(analysis.pitchAnalysis.accuracy))%")
        
        if let vibrato = analysis.vibratoAnalysis {
            print("\n✨ Vibrato Analysis:")
            print("   Detected: \(vibrato.detected)")
            print("   Quality: \(vibrato.quality.description)")
            print("   Frequency: \(String(format: "%.1f", vibrato.frequency))Hz")
            print("   Amplitude: \(Int(vibrato.amplitude)) cents")
            print("   Feedback: \(vibrato.feedback)")
        }
    }
}

class RealTimeFeedbackExample {
    
    func example() {
        let coach = RuleBasedVocalCoach()
        
        let targetPitch: Float = 261.63  // C4
        
        let userPitchSequence: [Float] = [
            255.0,  // Too low
            258.0,  // Still low
            260.0,  // Getting closer
            261.5,  // Perfect!
            262.5,  // Slightly high
            261.0   // Good
        ]
        
        print("🎤 Real-time Feedback:")
        for (index, userPitch) in userPitchSequence.enumerated() {
            let feedback = coach.provideRealTimeFeedback(
                currentPitch: userPitch,
                targetPitch: targetPitch
            )
            
            let deviation = feedback.pitchDifference
            print("\n   Sample \(index + 1):")
            print("      User: \(String(format: "%.1f", userPitch))Hz")
            print("      Deviation: \(String(format: "%.1f", deviation)) cents")
            print("      Status: \(feedback.feedbackType.color)")
            print("      Tip: \(feedback.suggestion)")
        }
    }
}

class ViewModelIntegrationExample {
    
    func exampleIntegration() {
        /*
        class PracticeDetailViewModel: ObservableObject {
            
            func finishPractice() {
                stopPratice()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.analyzePerformanceWithAI()
                }
            }
            
            func showResults() {
                if let analysis = aiAnalysis {
                    shouldShowAIResult = true
                }
            }
        }
        */
        
        print("📱 ViewModel Integration:")
        print("   1. User finishes practice")
        print("   2. stopPracticeAndAnalyze() called")
        print("   3. AI analyzes performance")
        print("   4. Results shown in AICoachResultView")
    }
}

class CustomThresholdsExample {
    
    func example() {
        
        let strictCoach = StrictPitchCoach()
        
        let userPitches: [Float] = [260.0, 261.0, 262.0]
        let targetPitches: [Float] = [261.63, 261.63, 261.63]
        
        let analysis = strictCoach.analyze(
            userPitches: userPitches,
            targetPitches: targetPitches
        )
        
        print("📊 Strict Analysis:")
        print("   Accuracy: \(Int(analysis.accuracy))%")
        print("   (Using 30 cents threshold instead of 50)")
    }
}

class StrictPitchCoach {
    
    func analyze(userPitches: [Float], targetPitches: [Float]) -> PitchAnalysis {
        var deviations: [Float] = []
        
        for (index, userPitch) in userPitches.enumerated() {
            let targetPitch = targetPitches[index]
            let deviation = 1200 * log2(userPitch / targetPitch)
            deviations.append(deviation)
        }
        
        let accurateCount = deviations.filter { abs($0) < 30.0 }.count
        let accuracy = Float(accurateCount) / Float(deviations.count) * 100.0
        
        let avgDeviation = deviations.reduce(0, +) / Float(deviations.count)
        
        return PitchAnalysis(
            accuracy: accuracy,
            avgDeviation: avgDeviation,
            maxDeviation: deviations.map { abs($0) }.max() ?? 0,
            pitchStability: 100,
            feedback: "Strict mode: \(Int(accuracy))% accuracy with 30 cents threshold",
            deviationPattern: .accurate
        )
    }
}

class AICoachExamples {
    
    static func runAll() {
        print("=" * 60)
        print("🤖 AI VOCAL COACH EXAMPLES")
        print("=" * 60)
        
        print("\n\n📝 Example 1: Basic Usage")
        print("-" * 60)
        BasicAICoachExample().example()
        
        print("\n\n📝 Example 2: Full Analysis with Vibrato")
        print("-" * 60)
        FullAnalysisExample().example()
        
        print("\n\n📝 Example 3: Real-time Feedback")
        print("-" * 60)
        RealTimeFeedbackExample().example()
        
        print("\n\n📝 Example 4: ViewModel Integration")
        print("-" * 60)
        ViewModelIntegrationExample().exampleIntegration()
        
        print("\n\n📝 Example 5: Custom Thresholds")
        print("-" * 60)
        CustomThresholdsExample().example()
        
        print("\n\n" + "=" * 60)
        print("✅ All examples completed!")
        print("=" * 60)
    }
}

private func * (left: String, right: Int) -> String {
    return String(repeating: left, count: right)
}