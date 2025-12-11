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
    
    var body: some View {
        ZStack {
            // Nền xanh đậm full màn
            LinearGradient(
                gradient: Gradient(colors: [
                    ColorDefine.purple201355.color,
                    ColorDefine.purple100932.color
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            
            VStack {
                // HEADER – luôn nằm trên cùng
                ZStack(alignment: .leading) {
                    Text("\(Localization.practiceBreathWith.localizedString) \"\(viewModel.breath.type)\"")
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.leading, 8.h)
                    
                    Button(action: {
                        if viewModel.phase != .ready &&
                            viewModel.phase != .retry &&
                            viewModel.phase != .completed {
                            viewModel.isShowDialogConfirm = true
                        } else {
                            onBack()
                        }
                    }) {
                        Img.icBackWhite.image
                            .foregroundColor(.white)
                            .padding()
                    }
                    .offset(x: (-1).h)
                }
                .padding(.top, 49.h)
                .padding(.horizontal, 16.h)
                
                // NỘI DUNG – canh giữa trong phần còn lại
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
                    }
                    Spacer()
                    if viewModel.getTotalStart() >= 2 {
                        Button(action: {
                            onBack()
                        }) {
                            Text(
                                Localization.nextLession.localizedString
                            )
                            .foregroundColor(.white)
                            .font(.roboto(.bold, size: 18))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50.w)
                            .background(ColorDefine.blue19A4FA.color)
                            .cornerRadius(5.w)
                        }
                        .padding(.horizontal, 12.w)
                        .padding(.bottom, 20.h)
                    }
                    if viewModel.phase == .ready || viewModel.phase == .retry {
                        Button(action: {
                            viewModel.phase = .ready
                            viewModel.startBreath()
                        }) {
                            Text(
                                viewModel.phase == .ready
                                ? Localization.start.localizedString
                                : Localization.tryAgain.localizedString
                            )
                            .foregroundColor(.white)
                            .font(.roboto(.bold, size: 18))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50.w)
                            .background(viewModel.getTotalStart() >= 2 ? ColorDefine.A4A4A4.color.opacity(0.4) : ColorDefine.blue19A4FA.color)
                            .cornerRadius(5.w)
                        }
                        .padding(.horizontal, 12.h)
                        .padding(.bottom, 70.h)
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
    }
    
    
    func onBack() {
        isPresent = false
        homeViewModel.hideTabbar = false
        breathViewModel.updateScore(id: viewModel.breath.id)
    }
    
}
