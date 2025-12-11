
import Foundation
import Accelerate

class VibratoDetector {
    
    func detectVibrato(pitchHistory: [Float]) -> VibratoAnalysis {
        guard pitchHistory.count >= 10 else {
            return VibratoAnalysis(
                detected: false,
                frequency: 0,
                amplitude: 0,
                quality: .none,
                feedback: "Không đủ dữ liệu để phát hiện vibrato"
            )
        }
        
        let smoothedPitches = smoothPitchData(pitchHistory)
        
        let oscillations = detectOscillations(pitches: smoothedPitches)
        
        let frequency = calculateVibratoFrequency(
            oscillations: oscillations,
            dataPoints: smoothedPitches.count
        )
        
        let amplitude = calculateVibratoAmplitude(pitches: smoothedPitches)
        
        let hasVibrato = isValidVibrato(frequency: frequency, amplitude: amplitude)
        
        let quality = evaluateVibratoQuality(
            frequency: frequency,
            amplitude: amplitude,
            detected: hasVibrato
        )
        
        let feedback = generateVibratoFeedback(quality: quality, frequency: frequency, amplitude: amplitude)
        
        return VibratoAnalysis(
            detected: hasVibrato,
            frequency: frequency,
            amplitude: amplitude,
            quality: quality,
            feedback: feedback
        )
    }
    
    
    private func smoothPitchData(_ pitches: [Float]) -> [Float] {
        guard pitches.count > 2 else { return pitches }
        
        var smoothed: [Float] = []
        let windowSize = 3
        
        for i in 0..<pitches.count {
            let start = max(0, i - windowSize/2)
            let end = min(pitches.count, i + windowSize/2 + 1)
            let window = Array(pitches[start..<end])
            let average = window.reduce(0, +) / Float(window.count)
            smoothed.append(average)
        }
        
        return smoothed
    }
    
    private func detectOscillations(pitches: [Float]) -> Int {
        guard pitches.count > 2 else { return 0 }
        
        var oscillationCount = 0
        var previousDirection: Direction = .neutral
        
        enum Direction {
            case up, down, neutral
        }
        
        for i in 1..<pitches.count {
            let diff = pitches[i] - pitches[i-1]
            
            guard abs(diff) > 5 else { continue }
            
            let currentDirection: Direction = diff > 0 ? .up : .down
            
            if previousDirection != .neutral && currentDirection != previousDirection {
                oscillationCount += 1
            }
            
            previousDirection = currentDirection
        }
        
        return oscillationCount
    }
    
    private func calculateVibratoFrequency(oscillations: Int, dataPoints: Int) -> Float {
        let samplingRate: Float = 100.0
        let durationSeconds = Float(dataPoints) / samplingRate
        
        let cycles = Float(oscillations) / 2.0
        let frequency = cycles / durationSeconds
        
        return frequency
    }
    
    private func calculateVibratoAmplitude(pitches: [Float]) -> Float {
        guard pitches.count > 1 else { return 0 }
        
        var peaks: [Float] = []
        var troughs: [Float] = []
        
        for i in 1..<(pitches.count - 1) {
            if pitches[i] > pitches[i-1] && pitches[i] > pitches[i+1] {
                peaks.append(pitches[i])
            } else if pitches[i] < pitches[i-1] && pitches[i] < pitches[i+1] {
                troughs.append(pitches[i])
            }
        }
        
        guard !peaks.isEmpty && !troughs.isEmpty else { return 0 }
        
        let avgPeak = peaks.reduce(0, +) / Float(peaks.count)
        let avgTrough = troughs.reduce(0, +) / Float(troughs.count)
        
        let amplitudeCents = abs(1200 * log2(avgPeak / avgTrough))
        
        return amplitudeCents
    }
    
    private func isValidVibrato(frequency: Float, amplitude: Float) -> Bool {
        
        let validFrequency = frequency >= 4.0 && frequency <= 9.0
        let validAmplitude = amplitude >= 15.0 && amplitude <= 80.0
        
        return validFrequency && validAmplitude
    }
    
    private func evaluateVibratoQuality(
        frequency: Float,
        amplitude: Float,
        detected: Bool
    ) -> VibratoAnalysis.VibratoQuality {
        
        guard detected else { return .none }
        
        let excellentFrequency = frequency >= 5.0 && frequency <= 7.0
        let excellentAmplitude = amplitude >= 20.0 && amplitude <= 50.0
        
        if excellentFrequency && excellentAmplitude {
            return .excellent
        }
        
        let goodFrequency = frequency >= 4.5 && frequency <= 8.0
        let goodAmplitude = amplitude >= 15.0 && amplitude <= 60.0
        
        if goodFrequency && goodAmplitude {
            return .good
        }
        
        return .needsWork
    }
    
    private func generateVibratoFeedback(
        quality: VibratoAnalysis.VibratoQuality,
        frequency: Float,
        amplitude: Float
    ) -> String {
        
        switch quality {
        case .excellent:
            return "✨ Vibrato tuyệt vời! Tự nhiên và mượt mà (Tần số: \(String(format: "%.1f", frequency))Hz, Biên độ: \(Int(amplitude)) cents)"
            
        case .good:
            var feedback = "👍 Vibrato ổn"
            
            if frequency < 5.0 {
                feedback += ", nhưng hơi chậm. Hãy rung nhanh hơn một chút"
            } else if frequency > 7.0 {
                feedback += ", nhưng hơi nhanh. Hãy rung chậm lại"
            }
            
            if amplitude < 20 {
                feedback += ". Biên độ hơi nhỏ, hãy rung rộng hơn"
            } else if amplitude > 50 {
                feedback += ". Biên độ hơi lớn, hãy rung nhỏ hơn"
            }
            
            return feedback
            
        case .needsWork:
            var issues: [String] = []
            
            if frequency < 4.0 {
                issues.append("rung quá chậm")
            } else if frequency > 8.0 {
                issues.append("rung quá nhanh")
            }
            
            if amplitude < 15 {
                issues.append("biên độ quá nhỏ")
            } else if amplitude > 70 {
                issues.append("biên độ quá lớn")
            }
            
            return "💪 Vibrato cần cải thiện: \(issues.joined(separator: ", ")). Luyện tập điều khiển rung giọng đều đặn hơn"
            
        case .none:
            return "ℹ️ Chưa phát hiện vibrato. Vibrato là kỹ thuật rung giọng nhẹ nhàng, tự nhiên. Hãy thử luyện tập!"
        }
    }
    
    func generateSuggestions(analysis: VibratoAnalysis) -> [ImprovementSuggestion] {
        var suggestions: [ImprovementSuggestion] = []
        
        if !analysis.detected {
            suggestions.append(ImprovementSuggestion(
                issue: "Chưa có vibrato",
                explanation: "Vibrato giúp giọng hát nghe tự nhiên và chuyên nghiệp hơn",
                solution: "Luyện tập vibrato bằng cách thư giãn thanh quản và để giọng rung tự nhiên. Bắt đầu với rung chậm rồi tăng dần tốc độ",
                priority: .low,
                relatedExerciseId: nil
            ))
        } else if analysis.quality == .needsWork {
            if analysis.frequency < 4.0 || analysis.frequency > 8.0 {
                suggestions.append(ImprovementSuggestion(
                    issue: "Tần số vibrato chưa chuẩn (\(String(format: "%.1f", analysis.frequency))Hz)",
                    explanation: "Vibrato chuẩn thường ở khoảng 5-7Hz",
                    solution: analysis.frequency < 4.0 ? "Tăng tốc độ rung giọng" : "Giảm tốc độ rung giọng",
                    priority: .medium,
                    relatedExerciseId: nil
                ))
            }
            
            if analysis.amplitude < 15 || analysis.amplitude > 70 {
                suggestions.append(ImprovementSuggestion(
                    issue: "Biên độ vibrato chưa chuẩn (\(Int(analysis.amplitude)) cents)",
                    explanation: "Biên độ vibrato chuẩn thường ở khoảng 20-50 cents",
                    solution: analysis.amplitude < 15 ? "Tăng biên độ rung (rung rộng hơn)" : "Giảm biên độ rung (rung nhỏ hơn)",
                    priority: .medium,
                    relatedExerciseId: nil
                ))
            }
        }
        
        return suggestions
    }
}