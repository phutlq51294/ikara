//
//  BreathPracticeContentView.swift
//  IKara
//
//  Created by phutlq on 20/11/25.
//

import SwiftUI

struct BreathPracticeContentView: View {
    @ObservedObject var viewModel: BreathDetailViewModel
    
    var body: some View {
        VStack(alignment: .center) {
            ZStack {
                if viewModel.phase == .ready {
                    VStack {
                        (
                            Text("Tạo âm \"\(viewModel.breath.type)\" trong ")
                                .foregroundColor(.white)
                            + Text("\(viewModel.breath.duration)s")
                                .foregroundColor(ColorDefine.blue19A4FA.color)
                            + Text(" và duy trì ")
                                .foregroundColor(.white)
                        )
                        .font(.roboto(.bold, size: 20))
                        .multilineTextAlignment(.center)
                        
                        Text("âm lượng ổn định")
                            .foregroundColor(ColorDefine.blue19A4FA.color)
                            .font(.roboto(.bold, size: 20))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 6.h)
                }
                if viewModel.phase == .prepare || viewModel.phase == .preparing || viewModel.phase == .start {
                    Text("\(Int(ceil(viewModel.remainingDuration / 1000)))s/\(viewModel.breath.duration)s")
                        .font(.roboto(.bold, size: 40))
                        .foregroundColor(.white)
                }
            }
            
            VolumeControlView(
                percent: $viewModel.percent,
                remainingDuration: viewModel.remainingDuration,
                totalDuration: viewModel.totalDuration
            )
            .padding(.top, 64.h)
        }
    }
}
