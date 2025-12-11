//
//  BreathResultView.swift
//  IKara
//
//  Created by phutlq on 20/11/25.
//

import SwiftUI

struct BreathResultView: View {
    @ObservedObject var viewModel: BreathDetailViewModel
    
    var body: some View {
        ZStack {
            VStack {
                // MARK: - Title
                Text("Bạn đã hoàn thành bài tập thở với \"\(viewModel.breath.type)\" trong \(viewModel.breath.duration)s")
                    .font(.roboto(.bold, size: 24))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 25.w)
                
                // MARK: - Stars
                HStack {
                    ForEach(0..<3) { index in
                        let totalStar = viewModel.getTotalStart()
                        if index < totalStar {
                            Img.icStarScoreActive.image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 80.w, height: 80.w)
                        } else {
                            Img.icStarScoreInactive.image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 80.w, height: 80.w)
                        }
                    }
                }
                .padding(.top, 46.h)
                
                // MARK: - Score ring
                ScoreRingView(
                    progress: CGFloat(viewModel.lastScore.rounded()) / 100.0,
                    current: Int(viewModel.lastScore.rounded()),
                    total: 100
                )
                .padding(.top, 34.h)
            }
        }
    }
}
