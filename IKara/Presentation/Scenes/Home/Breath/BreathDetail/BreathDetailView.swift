//
//  PracticeView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct BreathDetailView: View {
    @ObservedObject var viewModel: BreathDetailViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @EnvironmentObject var breathViewModel: BreathViewModel
    @Binding var isPresent: Bool
    @State private var headerAppeared = false
    @State private var contentAppeared = false
    @State private var buttonsAppeared = false
    
    var body: some View {
        ZStack {
            // Nền gradient hiện đại
            (homeViewModel.useModernUI ? ModernColors.bgGradient1() : LinearGradient(
                gradient: Gradient(colors: [
                    ColorDefine.purple201355.color,
                    ColorDefine.purple100932.color
                ]),
                startPoint: .top,
                endPoint: .bottom
            ))
            
            VStack {
                // HEADER – với animation slide từ trên xuống
                ZStack(alignment: .leading) {
                    Text("\(Localization.practiceBreathWith.localizedString) \"\(viewModel.breath.type)\"")
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.leading, 8.h)
                        .shadow(
                            color: homeViewModel.useModernUI ? ModernColors.electricCyan.opacity(0.3) : .clear,
                            radius: homeViewModel.useModernUI ? 8 : 0
                        )
                    
                    Button(action: {
                        if viewModel.phase != .ready &&
                            viewModel.phase != .retry &&
                            viewModel.phase != .completed {
                            viewModel.isShowDialogConfirm = true
                        } else {
                            onBack()
                        }
                    }) {
                        ZStack {
                            if homeViewModel.useModernUI {
                                Circle()
                                    .fill(ModernColors.darkPurple.opacity(0.6))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle()
                                            .stroke(ModernColors.electricCyan.opacity(0.3), lineWidth: 1)
                                    )
                            }
                            Img.icBackWhite.image
                                .foregroundColor(.white)
                        }
                        .padding()
                    }
                    .offset(x: (-1).h)
                }
                .padding(.top, 49.h)
                .padding(.horizontal, 16.h)
                .offset(y: headerAppeared ? 0 : -50)
                .opacity(headerAppeared ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: headerAppeared)
                
                // NỘI DUNG – với fade in animation
                VStack {
                    if (!viewModel.isOnboardingMode()) {
                        Group {
                            if [.retry, .completed].contains(viewModel.phase) {
                                BreathResultView(viewModel: viewModel)
                            } else {
                                BreathPracticeContentView(viewModel: viewModel)
                            }
                        }
                        .padding(.top, 88.h)
                        .opacity(contentAppeared ? 1 : 0)
                        .scaleEffect(contentAppeared ? 1 : 0.9)
                        .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2), value: contentAppeared)
                    }
                    Spacer()
                    if viewModel.getTotalStart() >= 2 {
                        ModernActionButton(
                            title: Localization.nextLession.localizedString,
                            useModernUI: homeViewModel.useModernUI,
                            isPrimary: true,
                            action: { onBack() }
                        )
                        .padding(.horizontal, 12.w)
                        .padding(.bottom, 20.h)
                        .offset(y: buttonsAppeared ? 0 : 30)
                        .opacity(buttonsAppeared ? 1 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: buttonsAppeared)
                    }
                    if viewModel.phase == .ready || viewModel.phase == .retry {
                        ModernActionButton(
                            title: viewModel.phase == .ready
                                ? Localization.start.localizedString
                                : Localization.tryAgain.localizedString,
                            useModernUI: homeViewModel.useModernUI,
                            isPrimary: viewModel.getTotalStart() < 2,
                            action: {
                                viewModel.phase = .ready
                                viewModel.startBreath()
                            }
                        )
                        .padding(.horizontal, 12.h)
                        .padding(.bottom, 70.h)
                        .offset(y: buttonsAppeared ? 0 : 30)
                        .opacity(buttonsAppeared ? 1 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4), value: buttonsAppeared)
                    }
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
                .padding(.horizontal, 24.w)
            }
            if viewModel.isOnboardingMode() {
                BreathGuideOverlayView(step: viewModel.showGuidelineStep, type: viewModel.breath.type) {
                    if viewModel.showGuidelineStep > 1 {
                        UserDefaults.standard.setBreathGuide()
                    }
                    viewModel.showGuidelineStep += viewModel.showGuidelineStep
                }
            }
            
            if viewModel.isShowDialogConfirm {
                DialogView(
                    title: "Bạn chắc chắn muốn thoát không?",
                    primaryButtonTitle: "Xác nhận",
                    primaryButtonTextColor: ColorDefine.blue19A4FA.color,
                    secondaryButtonTitle: "Hủy",
                    secondaryButtonTextColor: ColorDefine.gray8D8D8D.color,
                    onPrimaryButtonTap: {
                        onBack()
                        viewModel.isShowDialogConfirm = false
                    },
                    onSecondaryButtonTap: {
                        viewModel.isShowDialogConfirm = false
                    }
                )
            }
        }
        .hiddenNavigationBar()
        .edgesIgnoringSafeArea(.all)
        .onAppear {
            withAnimation {
                headerAppeared = true
                contentAppeared = true
                buttonsAppeared = true
            }
        }
    }
    
    
    func onBack() {
        isPresent = false
        homeViewModel.hideTabbar = false
        breathViewModel.updateScore(id: viewModel.breath.id)
    }
    
}
