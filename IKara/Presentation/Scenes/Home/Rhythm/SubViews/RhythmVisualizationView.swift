//
//  PracticeView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

// MARK: - Rhythm Visualization View
struct RhythmVisualizationView: View {
    @ObservedObject var viewModel: RhythmDetailViewModel
    
    var body: some View {
        GeometryReader { geo in
            RhythmVisualizationUIViewRepresentable(viewModel: viewModel)
                .frame(width: geo.size.width, height: 140.w)
        }
        .frame(height: 140.w)
    }
}

// MARK: - Rhythm Results View
struct RhythmResultsView: View {
    @Binding var perfectCount: Int
    @Binding var missedCount: Int
    @Binding var lateCount: Int
    @Binding var earlyCount: Int
    @Binding var accuracyScore: Int
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12.w) {
                if accuracyScore >= 25 {
                    Img.icStarScoreActive.image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                } else {
                    Img.icStarScoreInactive.image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                }
                
                if accuracyScore >= 50 {
                    Img.icStarScoreActive.image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                } else {
                    Img.icStarScoreInactive.image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                }
                
                if accuracyScore >= 75 {
                    Img.icStarScoreActive.image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                } else {
                    Img.icStarScoreInactive.image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                }
            }
            .padding(.bottom, 40)
            
            // Statistics
            HStack(spacing: 0) {
                // Đúng nhịp (Perfect)
                StatisticColumn(
                    value: perfectCount,
                    label: Localization.rhythmPerfect.localizedString,
                    valueColor: ColorDefine.blue19A4FA.color
                )
                
                // Lỡ nhịp (Missed)
                StatisticColumn(
                    value: missedCount,
                    label: Localization.rhythmMissed.localizedString,
                    valueColor: .white
                )
                
                // Chậm nhịp (Late)
                StatisticColumn(
                    value: lateCount,
                    label: Localization.rhythmLate.localizedString,
                    valueColor: .white
                )
                
                // Sớm nhịp (Early)
                StatisticColumn(
                    value: earlyCount,
                    label: Localization.rhythmEarly.localizedString,
                    valueColor: .white
                )
            }
            .padding(.horizontal, 20.w)
            .padding(.bottom, 40.w)
        }
    }
}
