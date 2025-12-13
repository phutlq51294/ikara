//
//  PracticeView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI
import Combine

struct RhythmDetailView: View {
    @EnvironmentObject var viewModel: RhythmDetailViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @EnvironmentObject var rhythmViewModel: RhythmViewModel
    @Binding var isPresent: Bool
    @State private var headerAppeared = false
    @State private var contentAppeared = false
    @State private var buttonAppeared = false
    
    var body: some View {
        ZStack {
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
                .edgesIgnoringSafeArea(.all)
                
                if viewModel.phase == .completed || viewModel.phase == .retry {
                    RhythmResultsView(
                        perfectCount: $viewModel.perfectCount,
                        missedCount: $viewModel.missedCount,
                        lateCount: $viewModel.lateCount,
                        earlyCount: $viewModel.earlyCount,
                        accuracyScore: $viewModel.accuracyScore
                    )
                } else {
                    VStack(spacing: 0) {
                        VStack(alignment: .leading) {
                            Text(viewModel.evaluationMessage)
                                .font(.roboto(.bold, size: 16))
                                .foregroundColor(
                                    viewModel.evaluationMessage.hasPrefix(Localization.rhythmPerfect.localizedString)
                                    ? ColorDefine.blue19A4FA.color
                                    : Color.white.opacity(0.5)
                                )
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 30.w)
                                .frame(width: 168.w, height: 30.w)
                        }.frame(maxWidth: .infinity, alignment: .leading)
                        if !viewModel.isClearVisualView {
                            RhythmVisualizationView(viewModel: viewModel)
                        }
                    }
                }
                
                VStack(spacing: 0) {
                    // Header với back button và title - với animation
                    ZStack(alignment: .leading) {
                        Text(Localization.rhythmBasicTitle.localizedString)
                            .font(.roboto(.bold, size: 18))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.leading, 8.w)
                            .shadow(
                                color: homeViewModel.useModernUI ? ModernColors.electricCyan.opacity(0.3) : .clear,
                                radius: homeViewModel.useModernUI ? 8 : 0
                            )
                        
                        Button(action: {
                            onBack()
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
                        .offset(x: (-1).w)
                    }
                    .padding(.top, 49.w)
                    .padding(.horizontal, 16.w)
                    .offset(y: headerAppeared ? 0 : -50)
                    .opacity(headerAppeared ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: headerAppeared)
                    
                    if viewModel.phase == .completed || viewModel.phase == .retry {
                        let feedbackText: String = {
                            switch viewModel.accuracyScore {
                            case ..<25:
                                return Localization.practiceResult0.localizedString
                            case 25..<50:
                                return Localization.practiceResult1.localizedString
                            case 50..<75:
                                return Localization.practiceResult2.localizedString
                            default:
                                return Localization.practiceResult3.localizedString
                            }
                        }()
                        
                        Text(feedbackText)
                            .font(.roboto(.bold, size: 24))
                            .foregroundColor(.white)
                            .padding(.horizontal, 35.w)
                            .multilineTextAlignment(.center)
                            .padding(.top, 110.w)
                    } else {
                        Text(viewModel.rhythmPart?.title ?? "")
                            .font(.roboto(.bold, size: 20))
                            .foregroundColor(.white)
                            .padding(.top, 110.w)
                            .padding(.horizontal, 35.w)
                            .multilineTextAlignment(.center)
                            .opacity(contentAppeared ? 1 : 0)
                            .scaleEffect(contentAppeared ? 1 : 0.9)
                            .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2), value: contentAppeared)
                    }
                    
                    Spacer()
                    
                    // Button "Nhấn để bắt đầu"
                    if viewModel.phase != .retry {
                        Button(action: {
                            if viewModel.phase == .ready {
                                viewModel.initRhythm()
                            }
                            
                            if viewModel.phase == .start {
                                // Kiểm tra xem có thể thêm userBeat không (prevBeat và nextBeat không phải rest)
                                if !viewModel.canAddUserBeat(at: viewModel.scrollOffset) {
                                    return
                                }
                                
                                // Lưu scrollOffset trực tiếp vào UserBeat.offset
                                // scrollOffset là contentOffset.x của ScrollView khi beat này được thêm vào
                                let initialUserBeat = UserBeat(beatType: .beat, offset: viewModel.scrollOffset)
                                
                                // Đánh giá độ chính xác của userBeat
                                let userBeatIndex = viewModel.userBeats.count
                                let evaluation = viewModel.evaluateUserBeat(
                                    initialUserBeat,
                                    userBeatIndex: userBeatIndex
                                )
                                
                                // Nếu có adjustedOffset (trong vùng tolerance), sử dụng vị trí đã điều chỉnh
                                let finalOffset = evaluation.adjustedOffset ?? viewModel.scrollOffset
                                let isPerfect = evaluation.beatAccuracy == .perfect
                                let newUserBeat = UserBeat(beatType: .beat, offset: finalOffset, isPerfect: isPerfect)
                                
                                let displayMessage = viewModel.formattedEvaluationMessage(for: evaluation)
                                viewModel.updateAccuracyScore(for: evaluation.beatAccuracy)
                                viewModel.updateStatistics(for: evaluation.beatAccuracy)
                                viewModel.showEvaluationMessage(displayMessage)
                                
                                // Thêm userBeat vào ViewModel
                                viewModel.userBeats.append(newUserBeat)
                            }
                            
                            if viewModel.phase == .completed {
                                onBack()
                            }
                        }) {
                            let titleButton: String = {
                                switch viewModel.phase {
                                case .ready:
                                    return Localization.tapToStart.localizedString
                                case .start:
                                    return Localization.tap.localizedString
                                case .completed:
                                    if viewModel.isNotLastPart() {
                                        return Localization.nextLession.localizedString
                                    }
                                    return Localization.complete.localizedString
                                case .retry:
                                    return ""
                                }
                            }()
                            
                            ModernActionButton(
                                title: titleButton,
                                useModernUI: homeViewModel.useModernUI,
                                isPrimary: true,
                                action: {
                                    if viewModel.phase == .ready {
                                        viewModel.initRhythm()
                                    }
                                    
                                    if viewModel.phase == .start {
                                        if !viewModel.canAddUserBeat(at: viewModel.scrollOffset) {
                                            return
                                        }
                                        
                                        let initialUserBeat = UserBeat(beatType: .beat, offset: viewModel.scrollOffset)
                                        let userBeatIndex = viewModel.userBeats.count
                                        let evaluation = viewModel.evaluateUserBeat(
                                            initialUserBeat,
                                            userBeatIndex: userBeatIndex
                                        )
                                        
                                        let finalOffset = evaluation.adjustedOffset ?? viewModel.scrollOffset
                                        let isPerfect = evaluation.beatAccuracy == .perfect
                                        let newUserBeat = UserBeat(beatType: .beat, offset: finalOffset, isPerfect: isPerfect)
                                        
                                        let displayMessage = viewModel.formattedEvaluationMessage(for: evaluation)
                                        viewModel.updateAccuracyScore(for: evaluation.beatAccuracy)
                                        viewModel.updateStatistics(for: evaluation.beatAccuracy)
                                        viewModel.showEvaluationMessage(displayMessage)
                                        viewModel.userBeats.append(newUserBeat)
                                    }
                                    
                                    if viewModel.phase == .completed {
                                        onBack()
                                    }
                                }
                            )
                            .frame(height: 50.w)
                        }
                        .padding(.horizontal, 36.w)
                        .padding(.bottom, viewModel.phase == .completed ? 20.w : 100.w)
                        .opacity(buttonAppeared ? 1 : 0)
                        .offset(y: buttonAppeared ? 0 : 30)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4), value: buttonAppeared)
                    }
                    
                    if viewModel.phase == .retry || viewModel.phase == .completed {
                        ModernActionButton(
                            title: Localization.tryAgain.localizedString,
                            useModernUI: homeViewModel.useModernUI,
                            isPrimary: viewModel.phase == .retry,
                            action: {
                                viewModel.retryPart()
                            }
                        )
                        .frame(height: 50.w)
                        .padding(.horizontal, 36.w)
                        .padding(.bottom, 100.w)
                        .opacity(buttonAppeared ? 1 : 0)
                        .offset(y: buttonAppeared ? 0 : 30)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.5), value: buttonAppeared)
                    }
                }
            }
            if !viewModel.isHideRhythmIntro {
                ZStack(alignment: .leading) {
                    Color.black.opacity(0.6)
                        .edgesIgnoringSafeArea(.all)
                    
                    VStack(alignment: .trailing, spacing: 0) {
                        // Tooltip màu tím
                        VStack(alignment: .center, spacing: 0) {
                            RestView(index: 0)
                                .padding(.bottom, 25.w)
                            VStack(spacing: 8.w) {
                                Text(Localization.rhythmIntroSkipMessage.localizedString)
                                    .font(.roboto(.medium, size: 16))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(width: 194.w, height: 74.w)
                            .background(ColorDefine.purple672FE4.color)
                            .cornerRadius(10.w)
                            .overlay(
                                // Mũi tên chỉ lên trên
                                TriangleShape()
                                    .fill(ColorDefine.purple672FE4.color)
                                    .frame(width: 12.w, height: 8.w)
                                    .offset(y: -8.w),
                                alignment: .top
                            )
                        }
                        
                        // Nút "Đã hiểu"
                        Button(action: {
                            viewModel.isHideRhythmIntro = true
                            UserDefaults.standard.hideRhythmIntro()
                        }) {
                            Text(Localization.rhythmIntroUnderstood.localizedString)
                                .font(.roboto(.medium, size: 14))
                                .foregroundColor(ColorDefine.purple672FE4.color)
                                .frame(width: 86.w, height: 30.w)
                                .background(Color.white)
                                .cornerRadius(20.w)
                        }
                        .padding(.top, 4.w)
                    }
                    .offset(x: 98.w, y: 63.w)
                }
            }
        }
        .hiddenNavigationBar()
        .edgesIgnoringSafeArea(.all)
        .onAppear {
            withAnimation {
                headerAppeared = true
                contentAppeared = true
                buttonAppeared = true
            }
        }
    }
    
    func onBack() {
        viewModel.isClearVisualView = true
        rhythmViewModel.rhythmDetailViewModel?.closeAudioKit()
        rhythmViewModel.rhythmDetailViewModel = nil
        isPresent = false
        homeViewModel.hideTabbar = false
        rhythmViewModel.getRhythms()
    }
}

// Shape cho mũi tên tam giác chỉ lên trên
struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    let rhythmParts: [RhythmPart] = []
    let sampleRhythmPart = RhythmPart(
        id: 1,
        title: "Sample",
        pattern: "beat,rest,rest,rest",
        score: 0,
        status: StatusLesson.ready.rawValue
    )
    let viewModel = RhythmDetailViewModel(rhythmParts: rhythmParts, rhythmPart: sampleRhythmPart)
    return RhythmDetailView(isPresent: .constant(true))
        .environmentObject(viewModel)
}
