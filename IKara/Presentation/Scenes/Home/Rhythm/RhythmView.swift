//
//  LessionView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct RhythmView: View {
    @EnvironmentObject var viewModel: RhythmViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @State private var itemsAppeared = false
    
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
            VStack {
                TabHeader(title: Localization.rhythm.localizedString)
                if viewModel.rhythmParts.isEmpty {
                    LoadingView()
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    // Nội dung cuộn - mở rộng để chiếm toàn bộ không gian còn lại
                    ScrollView(showsIndicators: false) {
                        VStack {
                            ForEach(Array(viewModel.rhythmParts.enumerated()), id: \.element.id) { index, part in
                                RhythmItemView(
                                    rhythmPart: part,
                                    useModernUI: homeViewModel.useModernUI,
                                    onTapStart: {
                                        homeViewModel.hideTabbar = true
                                        viewModel.onTapItem(rhythmPart: part)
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
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .navigationDestinationIfAvailable($viewModel.isPresentedDetail, destination: {
            destinationView
        })
        .edgesIgnoringSafeArea(.all)
        .onAppear {
            viewModel.getRhythms()
            withAnimation {
                itemsAppeared = true
            }
        }
    }
    
    @ViewBuilder var destinationView: some View {
        if let detailViewModel = viewModel.rhythmDetailViewModel {
            RhythmDetailView(
                isPresent: $viewModel.isPresentedDetail
            )
            .hiddenNavigationBar()
            .environmentObject(homeViewModel)
            .environmentObject(viewModel)
            .environmentObject(detailViewModel)
        } else {
            Color.clear
        }
    }
    
    private var contentTopPadding: CGFloat {
        TabHeaderDefaults.contentTopPadding
    }
}

struct RhythmItemView: View {
    let rhythmPart: RhythmPart
    let useModernUI: Bool
    var onTapStart: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        ZStack {
            let locked = rhythmPart.status == StatusLesson.locked.rawValue
            
            // Glow background effect
            if useModernUI && !locked {
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        RadialGradient(
                            colors: [ModernColors.electricPurple.opacity(0.3), .clear],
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
                        colors: locked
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
                                colors: locked
                                ? [Color.white.opacity(0.1), Color.white.opacity(0.05)]
                                : [ModernColors.electricPurple.opacity(0.6), ModernColors.neonBlue.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: locked ? 1 : 2
                        )
                    : nil
                )
                .shadow(
                    color: useModernUI && !locked ? ModernColors.electricPurple.opacity(0.4) : .clear,
                    radius: useModernUI && !locked ? 20 : 0,
                    y: useModernUI && !locked ? 10 : 0
                )
            
            VStack {
                // Title
                Text(rhythmPart.title)
                    .font(.roboto(.bold, size: 20))
                    .foregroundColor(locked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 55.w)
                
                // Stars (tạm thời fix 1 sao vàng, 2 sao xám như design)
                HStack {
                    if locked {
                        Img.icStarScoreLocked.image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 34)
                        
                        Img.icStarScoreLocked.image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 34)
                        
                        Img.icStarScoreLocked.image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 34)
                    } else {
                        if rhythmPart.score >= 25 {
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
                        
                        if rhythmPart.score >= 50 {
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
                        
                        if rhythmPart.score >= 75 {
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
                .padding(.top, 22.h)
                
                // Subtitle: "Hãy bắt đầu nào!"
                Text(Localization.letStart.localizedString)
                    .font(.roboto(.regular, size: 16))
                    .foregroundColor(locked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 22.h)
                
                Button(action: locked ? {} : onTapStart) {
                    HStack {
                        // Nếu có trạng thái khóa thì mở đoạn này
                         if locked {
                             Img.icLock.image
                                 .resizable()
                                 .aspectRatio(contentMode: .fit)
                                 .frame(width: 20.h, height: 20.h)
                         }
                        Text(Localization.start.localizedString)
                            .font(.roboto(.bold, size: 24))
                            .foregroundColor(locked ? ColorDefine.gray7B7B7B.color : .white)
                    }
                    .frame(width: 188.w, height: 60.h)
                }
                .background(
                    Group {
                        if locked {
                            if useModernUI {
                                ModernColors.darkPurple
                            } else {
                                ColorDefine.purple190F47.color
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
                .cornerRadius(50.h)
                .shadow(
                    color: (!locked && useModernUI) ? ModernColors.electricCyan.opacity(0.6) : .clear,
                    radius: (!locked && useModernUI) ? (isPressed ? 8 : 15) : 0,
                    y: (!locked && useModernUI) ? (isPressed ? 3 : 8) : 0
                )
                .scaleEffect(isPressed ? 0.95 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
                .padding(.top, 20.h)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if !locked { isPressed = true } }
                        .onEnded { _ in isPressed = false }
                )
            }
            .padding(.vertical, 26.h)
        }
    }
}

#Preview {
    RhythmView()
}
