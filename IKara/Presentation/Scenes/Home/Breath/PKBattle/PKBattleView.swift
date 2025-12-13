//
//  PKBattleView.swift
//  IKara
//
//  Created by Kilo Code on 13/12/2024.
//

import SwiftUI

struct PKBattleView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var homeViewModel: HomeViewModel
    @StateObject private var viewModel = PKBattleViewModel()
    
    var body: some View {
        ZStack {
            backgroundGradient
            
            VStack(spacing: 0) {
                headerView
                
                switch viewModel.battleState {
                case .lobby:
                    PKLobbyView(viewModel: viewModel)
                        .environmentObject(homeViewModel)
                case .searching:
                    SearchingView()
                case .matchFound:
                    MatchFoundView(opponent: viewModel.opponent!)
                case .preparing:
                    PreparingView(player: viewModel.player, opponent: viewModel.opponent!)
                case .singing:
                    SingingView(player: viewModel.player, opponent: viewModel.opponent!)
                case .evaluating:
                    EvaluatingView()
                case .result:
                    ResultView(player: viewModel.player, opponent: viewModel.opponent!, winner: viewModel.winner)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private var backgroundGradient: some View {
        Group {
            if homeViewModel.useModernUI {
                ModernColors.bgGradient1()
            } else {
                LinearGradient(
                    gradient: Gradient(colors: [
                        ColorDefine.blue201355.color,
                        ColorDefine.blue100932.color
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .edgesIgnoringSafeArea(.all)
    }
    
    private var headerView: some View {
        HStack {
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28.w))
                    .foregroundColor(
                        homeViewModel.useModernUI
                        ? ModernColors.electricCyan.opacity(0.7)
                        : .white.opacity(0.7)
                    )
            }
            
            Spacer()
            
            Text("PK Battle")
                .font(.roboto(.bold, size: 20.h))
                .foregroundColor(.white)
            
            Spacer()
            
            Color.clear
                .frame(width: 28.w, height: 28.w)
        }
        .padding(.horizontal, 20.w)
        .padding(.top, ScreenUtils.legacyStackTopInset + 10.h)
        .padding(.bottom, 20.h)
    }
}