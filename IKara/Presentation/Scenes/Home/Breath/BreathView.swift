//
//  LessionView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct BreathView: View {
    @EnvironmentObject var viewModel: BreathViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @State private var itemsAppeared = false
    @State private var showPKBattle = false
    
    var body: some View {
        ZStack {
            (homeViewModel.useModernUI ? ModernColors.bgGradient1() : LinearGradient(
                gradient: Gradient(colors: [
                    ColorDefine.blue201355.color,
                    ColorDefine.blue100932.color
                ]),
                startPoint: .top,
                endPoint: .bottom
            ))
            
            VStack(spacing: 0) {
                customHeader
                
                // List bài tập
                if viewModel.breathParts.isEmpty {
                    LoadingView()
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack {
                            ForEach(Array(viewModel.breathParts.enumerated()), id: \.element.id) { index, part in
                                BreathItemView(
                                    breath: part,
                                    isLocked: isLocked(wrapper: part),
                                    useModernUI: homeViewModel.useModernUI,
                                    onTapStart: {
                                        viewModel.onTapItem(breathPart: part.breathPart)
                                        homeViewModel.hideTabbar = true
                                    }
                                )
                                .padding(.bottom, 22.h)
                                .padding(.horizontal, 24.5.w)
                                .offset(y: itemsAppeared ? 0 : 50)
                                .opacity(itemsAppeared ? 1 : 0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1), value: itemsAppeared)
                            }
                        }
                        .padding(.bottom, 70.h)
                    }
                }
            }
            
            if homeViewModel.showNewFeatures {
                FloatingPKButton(showPKBattle: $showPKBattle)
                    .environmentObject(homeViewModel)
                    .zIndex(999)
            }
        }
        .sheet(isPresented: $showPKBattle) {
            PKBattleView()
                .environmentObject(homeViewModel)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .navigationDestinationIfAvailable($viewModel.isPresentedDetail, destination: {
            ZStack {
                if let path = viewModel.currentBreathPart {
                    BreathDetailView(
                        viewModel: BreathDetailViewModel(breathPath: path),
                        isPresent: $viewModel.isPresentedDetail
                    )
                    .hiddenNavigationBar()
                    .environmentObject(homeViewModel)
                    .environmentObject(viewModel)
                }
            }
        })
        .hiddenNavigationBar()
        .onAppear {
            viewModel.getBreathParts()
            withAnimation {
                itemsAppeared = true
            }
        }
        .edgesIgnoringSafeArea(.all)
    }
    
    func isLocked(wrapper: BreathWrapper) -> Bool {
        if let index = viewModel.breathParts.firstIndex(where: { $0.id == wrapper.id }) {
            // Phần đầu tiên luôn mở
            if index == 0 { return false }
            
            let previousScore = viewModel.breathParts[index - 1].score?.score ?? 0
            return previousScore < 50
        }
        return true
    }
    
    private var contentTopPadding: CGFloat {
        TabHeaderDefaults.contentTopPadding
    }
    
    private var customHeader: some View {
        VStack(spacing: 0) {
            HStack {
                Text(Localization.practiceBreath.localizedString)
                    .font(.roboto(.bold, size: 24))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, 24.w)
            .padding(.top, contentTopPadding)
            .padding(.bottom, 16.h)
        }
    }
}

struct BreathItemView: View {
    let breath: BreathWrapper
    let isLocked: Bool
    let useModernUI: Bool
    var onTapStart: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        ZStack {
            // Glow background effect
            if useModernUI && !isLocked {
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        RadialGradient(
                            colors: [ModernColors.electricCyan.opacity(0.3), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .blur(radius: 25)
            }
            
            RoundedRectangle(cornerRadius: useModernUI ? 28 : 22)
                .fill(
                    useModernUI ?
                    LinearGradient(
                        colors: isLocked
                        ? [ModernColors.darkPurple.opacity(0.6), ModernColors.darkPurple.opacity(0.8)]
                        : [ModernColors.deepPurple.opacity(0.8), ModernColors.darkPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [ColorDefine.purple29196B.color],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    useModernUI ?
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(
                            LinearGradient(
                                colors: isLocked
                                ? [Color.white.opacity(0.1), Color.white.opacity(0.05)]
                                : [ModernColors.electricCyan.opacity(0.6), ModernColors.neonBlue.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isLocked ? 1 : 2
                        )
                    : nil
                )
                .shadow(
                    color: useModernUI && !isLocked ? ModernColors.electricCyan.opacity(0.4) : .clear,
                    radius: useModernUI && !isLocked ? 20 : 0,
                    y: useModernUI && !isLocked ? 10 : 0
                )
            
            VStack {
                // Title
                Text("Tập thở với \"\(breath.breathPart.type)\" và duy trì trong \(breath.breathPart.duration)s")
                    .font(.roboto(.bold, size: 20))
                    .foregroundColor(isLocked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 55.w)
                
                let filled = stars(for: breath.score?.score ?? 0)
                
                HStack {
                    ForEach(0..<3) { index in
                        if isLocked {
                            Img.icStarScoreLocked.image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 34, height: 34)
                        } else {
                            if index < filled {
                                Img.icStarScoreActive.image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 34, height: 34)
                            } else {
                                Img.icStarScoreInactive.image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 34, height: 34)
                            }
                        }
                    }
                }
                .padding(.top, 22.h)
                
                // Subtitle: "Hãy bắt đầu nào!"
                Text("Hãy bắt đầu nào!")
                    .font(.roboto(.regular, size: 16))
                    .foregroundColor(isLocked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 22.h)
                
                
                Button(action: isLocked ? {} : onTapStart) {
                    HStack {
                        // Nếu có trạng thái khóa thì mở đoạn này
                        if isLocked {
                            Img.icLock.image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 20.h, height: 20.h)
                        }
                        Text(Localization.start.localizedString)
                            .font(.roboto(.bold, size: 24))
                            .foregroundColor(isLocked ? ColorDefine.gray7B7B7B.color : .white)
                    }
                    .frame(width: 188.w, height: 60.h)
                }
                .background(
                    Group {
                        if isLocked {
                            if useModernUI {
                                ModernColors.darkPurple
                            } else {
                                ColorDefine.blue190E48.color
                            }
                        } else {
                            if useModernUI {
                                LinearGradient(
                                    colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            } else {
                                LinearGradient(
                                    colors: [ColorDefine.blue19A4FA.color],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            }
                        }
                    }
                )
                .foregroundColor(.white)
                .cornerRadius(50)
                .shadow(
                    color: (!isLocked && useModernUI) ? ModernColors.electricCyan.opacity(0.6) : .clear,
                    radius: (!isLocked && useModernUI) ? (isPressed ? 8 : 15) : 0,
                    y: (!isLocked && useModernUI) ? (isPressed ? 3 : 8) : 0
                )
                .scaleEffect(isPressed ? 0.95 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
                .disabled(isLocked)
                .padding(.top, 20.h)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if !isLocked { isPressed = true } }
                        .onEnded { _ in isPressed = false }
                )
            }
            .padding(.vertical, 26.h)
        }
    }
    
    private func stars(for score: Int) -> Int {
        switch score {
        case ..<25: return 0
        case 25..<50: return 1
        case 50..<75: return 2
        default: return 3
        }
    }
}
