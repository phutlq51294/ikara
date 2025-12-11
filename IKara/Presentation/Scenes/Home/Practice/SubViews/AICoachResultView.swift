//
//  AICoachResultView.swift
//  IKara
//
//  Created by AI Vocal Coach on 11/12/2024.
//

import SwiftUI

struct AICoachResultView: View {
    let analysis: VocalAnalysis
    let onClose: VoidCallBack
    let onRetry: VoidCallBack
    
    var body: some View {
        ZStack {
            // Background
            Color.black.opacity(0.9)
                .edgesIgnoringSafeArea(.all)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24.h) {
                    // Header
                    headerView
                    
                    // Overall Score Card
                    overallScoreCard
                    
                    // Pitch Analysis
                    pitchAnalysisCard
                    
                    // Vibrato Analysis (if available)
                    if let vibrato = analysis.vibratoAnalysis {
                        vibratoAnalysisCard(vibrato)
                    }
                    
                    // Suggestions
                    if !analysis.suggestions.isEmpty {
                        suggestionsSection
                    }
                    
                    // Action Buttons
                    actionButtons
                }
                .padding(.horizontal, 24.w)
                .padding(.top, 60.h)
                .padding(.bottom, 40.h)
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("🎤 AI Vocal Coach")
                .font(.roboto(.bold, size: 24.h))
                .foregroundColor(.white)
            
            Spacer()
            
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 20.h))
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: - Overall Score Card
    private var overallScoreCard: some View {
        VStack(spacing: 16.h) {
            // Score Circle
            ZStack {
                Circle()
                    .stroke(ColorDefine.blue190E48.color, lineWidth: 8.w)
                    .frame(width: 150.w, height: 150.w)
                
                Circle()
                    .trim(from: 0, to: CGFloat(analysis.overallScore / 100))
                    .stroke(
                        LinearGradient(
                            colors: [ColorDefine.blue19A4FA.color, ColorDefine.blue76CBFF.color],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8.w, lineCap: .round)
                    )
                    .frame(width: 150.w, height: 150.w)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: analysis.overallScore)
                
                VStack(spacing: 4.h) {
                    Text("\(Int(analysis.overallScore))")
                        .font(.roboto(.bold, size: 48.h))
                        .foregroundColor(.white)
                    
                    Text(analysis.scoreRating.emoji)
                        .font(.system(size: 24.h))
                }
            }
            
            // Rating Text
            Text(analysis.scoreRating.rawValue)
                .font(.roboto(.bold, size: 20.h))
                .foregroundColor(.white)
            
            Text(analysis.pitchAnalysis.feedback)
                .font(.roboto(.regular, size: 14.h))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20.w)
        }
        .padding(.vertical, 24.h)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(ColorDefine.purple29196B.color)
        )
    }
    
    // MARK: - Pitch Analysis Card
    private var pitchAnalysisCard: some View {
        VStack(alignment: .leading, spacing: 16.h) {
            Text("📊 Phân tích cao độ")
                .font(.roboto(.bold, size: 18.h))
                .foregroundColor(.white)
            
            // Metrics Grid
            VStack(spacing: 12.h) {
                metricRow(
                    title: "Độ chính xác",
                    value: "\(Int(analysis.pitchAnalysis.accuracy))%",
                    color: colorForScore(analysis.pitchAnalysis.accuracy)
                )
                
                metricRow(
                    title: "Độ ổn định",
                    value: "\(Int(analysis.pitchAnalysis.pitchStability))%",
                    color: colorForScore(analysis.pitchAnalysis.pitchStability)
                )
                
                metricRow(
                    title: "Sai lệch trung bình",
                    value: "\(Int(abs(analysis.pitchAnalysis.avgDeviation))) cents",
                    color: colorForDeviation(abs(analysis.pitchAnalysis.avgDeviation))
                )
            }
            
            // Pattern Info
            if analysis.pitchAnalysis.deviationPattern != .accurate {
                HStack(spacing: 8.w) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(ColorDefine.blue19A4FA.color)
                    
                    Text(patternDescription(analysis.pitchAnalysis.deviationPattern))
                        .font(.roboto(.regular, size: 14.h))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(12.h)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(ColorDefine.blue190E48.color)
                )
            }
        }
        .padding(20.h)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(ColorDefine.purple29196B.color.opacity(0.8))
        )
    }
    
    // MARK: - Vibrato Analysis Card
    private func vibratoAnalysisCard(_ vibrato: VibratoAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 16.h) {
            Text("✨ Phân tích Vibrato")
                .font(.roboto(.bold, size: 18.h))
                .foregroundColor(.white)
            
            if vibrato.detected {
                VStack(spacing: 12.h) {
                    HStack {
                        Text("Chất lượng:")
                            .font(.roboto(.regular, size: 14.h))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                        
                        Text(vibrato.quality.description)
                            .font(.roboto(.bold, size: 14.h))
                            .foregroundColor(colorForVibratoQuality(vibrato.quality))
                    }
                    
                    HStack {
                        Text("Tần số:")
                            .font(.roboto(.regular, size: 14.h))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                        
                        Text("\(String(format: "%.1f", vibrato.frequency)) Hz")
                            .font(.roboto(.medium, size: 14.h))
                            .foregroundColor(.white)
                    }
                    
                    HStack {
                        Text("Biên độ:")
                            .font(.roboto(.regular, size: 14.h))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                        
                        Text("\(Int(vibrato.amplitude)) cents")
                            .font(.roboto(.medium, size: 14.h))
                            .foregroundColor(.white)
                    }
                }
                
                Text(vibrato.feedback)
                    .font(.roboto(.regular, size: 14.h))
                    .foregroundColor(.white.opacity(0.9))
                    .padding(12.h)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(ColorDefine.blue190E48.color)
                    )
            } else {
                Text(vibrato.feedback)
                    .font(.roboto(.regular, size: 14.h))
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .padding(20.h)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(ColorDefine.purple29196B.color.opacity(0.8))
        )
    }
    
    // MARK: - Suggestions Section
    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 16.h) {
            Text("💡 Đề xuất cải thiện")
                .font(.roboto(.bold, size: 18.h))
                .foregroundColor(.white)
            
            ForEach(Array(analysis.suggestions.enumerated()), id: \.offset) { index, suggestion in
                suggestionCard(suggestion, index: index)
            }
        }
    }
    
    private func suggestionCard(_ suggestion: ImprovementSuggestion, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 8.h) {
            HStack {
                Text(suggestion.priority.emoji)
                    .font(.system(size: 16.h))
                
                Text(suggestion.issue)
                    .font(.roboto(.bold, size: 14.h))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            Text(suggestion.explanation)
                .font(.roboto(.regular, size: 13.h))
                .foregroundColor(.white.opacity(0.8))
            
            Text("💪 \(suggestion.solution)")
                .font(.roboto(.medium, size: 13.h))
                .foregroundColor(ColorDefine.blue19A4FA.color)
        }
        .padding(16.h)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(ColorDefine.purple29196B.color.opacity(0.8))
        )
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        HStack(spacing: 16.w) {
            Button(action: onRetry) {
                Text("Thử lại")
                    .font(.roboto(.bold, size: 16.h))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50.h)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(ColorDefine.blue190E48.color)
                    )
            }
            
            Button(action: onClose) {
                Text("Đóng")
                    .font(.roboto(.bold, size: 16.h))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50.h)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(ColorDefine.blue19A4FA.color)
                    )
            }
        }
    }
    
    // MARK: - Helper Views
    private func metricRow(title: String, value: String, color: Color) -> some View {
        HStack {
            Text(title)
                .font(.roboto(.regular, size: 14.h))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            Text(value)
                .font(.roboto(.bold, size: 14.h))
                .foregroundColor(color)
        }
    }
    
    // MARK: - Helper Functions
    private func colorForScore(_ score: Float) -> Color {
        switch score {
        case 80...100:
            return Color.green
        case 60..<80:
            return ColorDefine.blue19A4FA.color
        case 40..<60:
            return Color.yellow
        default:
            return Color.red
        }
    }
    
    private func colorForDeviation(_ deviation: Float) -> Color {
        switch deviation {
        case 0..<30:
            return Color.green
        case 30..<60:
            return Color.yellow
        default:
            return Color.red
        }
    }
    
    private func colorForVibratoQuality(_ quality: VibratoAnalysis.VibratoQuality) -> Color {
        switch quality {
        case .excellent:
            return Color.green
        case .good:
            return ColorDefine.blue19A4FA.color
        case .needsWork:
            return Color.yellow
        case .none:
            return Color.gray
        }
    }
    
    private func patternDescription(_ pattern: PitchAnalysis.DeviationPattern) -> String {
        switch pattern {
        case .tendToSingFlat:
            return "Xu hướng: Thường hát thấp hơn nốt chuẩn"
        case .tendToSingSharp:
            return "Xu hướng: Thường hát cao hơn nốt chuẩn"
        case .unstable:
            return "Xu hướng: Giọng hát chưa ổn định"
        case .accurate:
            return "Xu hướng: Chính xác tốt"
        }
    }
}

#Preview {
    AICoachResultView(
        analysis: VocalAnalysis(
            overallScore: 85,
            pitchAnalysis: PitchAnalysis(
                accuracy: 82,
                avgDeviation: 25,
                maxDeviation: 80,
                pitchStability: 75,
                feedback: "Tốt! Hầu hết các nốt đều chính xác.",
                deviationPattern: .tendToSingFlat
            ),
            rhythmAnalysis: nil,
            breathAnalysis: nil,
            vibratoAnalysis: VibratoAnalysis(
                detected: true,
                frequency: 6.5,
                amplitude: 35,
                quality: .excellent,
                feedback: "Vibrato tuyệt vời!"
            ),
            suggestions: [
                ImprovementSuggestion(
                    issue: "Thường hát thấp hơn",
                    explanation: "Bạn có xu hướng hát ở cao độ thấp hơn",
                    solution: "Hãy cố gắng hát cao hơn một chút",
                    priority: .high,
                    relatedExerciseId: 1
                )
            ],
            timestamp: Date()
        ),
        onClose: {},
        onRetry: {}
    )
}