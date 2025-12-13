import SwiftUI
import AVKit

struct LessonDetailView: View {
    @Binding var progress: Double
    @Binding var isPresent: Bool
    let image: String
    @EnvironmentObject var homeViewModel: HomeViewModel
    @EnvironmentObject var viewModel: LessonDetailViewModel
    @EnvironmentObject var parentViewModel: LessonViewModel
    @State private var headerAppeared = false
    @State private var videoAppeared = false
    @State private var descriptionAppeared = false
    @State private var buttonAppeared = false
    
    var body: some View {
        ZStack {
            Group {
                if homeViewModel.useModernUI {
                    ModernColors.bgGradient1()
                } else {
                    backgroundGradient
                }
            }
            
            VStack(spacing: 0) {
                // Header với animation
                ZStack(alignment: .topLeading) {
                    Text(viewModel.formattedTitle)
                        .font(.roboto(.bold, size: 18.h))
                        .padding(.horizontal, 40.w)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 13.h)
                        .padding(.bottom, 21.h)
                        .shadow(
                            color: homeViewModel.useModernUI ? ModernColors.electricCyan.opacity(0.3) : .clear,
                            radius: homeViewModel.useModernUI ? 8 : 0
                        )
                    
                    if !viewModel.showReviewScreen {
                        Button(action: {
                            viewModel.onBackButtonTapped(
                                hideTabbar: {
                                    homeViewModel.hideTabbar = false
                                },
                                dismiss: {
                                    parentViewModel.detailViewModel = nil
                                    isPresent = false
                                }
                            )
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
                                    .resizable()
                                    .frame(width: 18.w, height: 18.w)
                                    .foregroundColor(.white)
                            }
                            .padding()
                        }
                        .offset(x: (-5).w, y: -1.h)
                        .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(.top, 1.h)
                .animation(.easeInOut, value: viewModel.showReviewScreen)
                .offset(y: headerAppeared ? 0 : -50)
                .opacity(headerAppeared ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: headerAppeared)
                
                if viewModel.showQuestions {
                    LessonQuestionsView(
                        questions: viewModel.questions,
                        onComplete: { completionPercentage in
                            viewModel.onCompleteQuestions(
                                completionPercentage: completionPercentage,
                                currentProgressBinding: progress
                            ) { newProgress in
                                progress = newProgress
                            }
                        },
                        onDismiss: {
                            viewModel.onDismissQuestions(
                                hideTabbar: {
                                    homeViewModel.hideTabbar = false
                                },
                                dismiss: {
                                    parentViewModel.detailViewModel = nil
                                    isPresent = false
                                }
                            )
                        },
                        showResult: $viewModel.showResult,
                        resultScore: $viewModel.resultScore,
                        resultHighlight: $viewModel.resultHighlight,
                        showReviewScreen: $viewModel.showReviewScreen
                    )
                    .padding(.top, 6.5.h)
                    .transition(.move(edge: .bottom))
                } else {
                    // Video Player với animation
                    LessonVideoPlayerView(
                        videoURL: viewModel.videoURL,
                        videoPlayerManager: viewModel.videoPlayerManager
                    )
                    .padding(.top, 6.5.h)
                    .frame(maxWidth: .infinity, maxHeight: 227.w, alignment: .topLeading)
                    .opacity(videoAppeared ? 1 : 0)
                    .scaleEffect(videoAppeared ? 1 : 0.95)
                    .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2), value: videoAppeared)
                    
                    // Description Card với animation
                    VStack(alignment: .leading, spacing: 10.h) {
                        Text(viewModel.description)
                            .font(.roboto(.bold, size: 18.h))
                            .foregroundColor(.white)
                            .padding(.leading, (-4).w)
                            .padding(.top, (-1).h)
                        
                        VStack(alignment: .leading, spacing: 3.h) {
                            ForEach(viewModel.focusPoints, id: \.self) { point in
                                HStack(alignment: .top, spacing: 8.w) {
                                    Text("•")
                                        .font(.roboto(.regular, size: 18.h))
                                        .foregroundColor(.white)
                                    Text(point)
                                        .font(.roboto(.regular, size: 16.h))
                                        .foregroundColor(.white)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                        }
                        .padding(.leading, (-4).w)
                    }
                    .padding(.vertical, 13.h)
                    .padding(.horizontal, 18.w)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(
                        RoundedRectangle(cornerRadius: homeViewModel.useModernUI ? 20 : 10)
                            .fill(
                                homeViewModel.useModernUI
                                ? LinearGradient(
                                    colors: [ModernColors.deepPurple.opacity(0.8), ModernColors.darkPurple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(colors: [ColorDefine.purple2F1E73.color], startPoint: .top, endPoint: .bottom)
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: homeViewModel.useModernUI ? 20 : 10)
                            .stroke(
                                homeViewModel.useModernUI
                                ? LinearGradient(
                                    colors: [ModernColors.electricPurple.opacity(0.5), ModernColors.neonBlue.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(colors: [Color.white.opacity(0.85)], startPoint: .top, endPoint: .bottom),
                                lineWidth: homeViewModel.useModernUI ? 2 : 1
                            )
                    )
                    .shadow(
                        color: homeViewModel.useModernUI ? ModernColors.electricPurple.opacity(0.3) : .clear,
                        radius: homeViewModel.useModernUI ? 15 : 0,
                        y: homeViewModel.useModernUI ? 8 : 0
                    )
                    .padding(.horizontal, 16.w)
                    .padding(.top, 33.h)
                    .opacity(descriptionAppeared ? 1 : 0)
                    .offset(y: descriptionAppeared ? 0 : 30)
                    .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.4), value: descriptionAppeared)
                    
                    Spacer()
                    // Answer Questions Button với animation
                    ModernActionButton(
                        title: Localization.answerQuestions.localizedString,
                        useModernUI: homeViewModel.useModernUI,
                        isPrimary: true,
                        action: {
                            withAnimation(.easeInOut) {
                                viewModel.onAnswerQuestions()
                            }
                        }
                    )
                    .frame(width: 382.w, height: 50.h)
                    .padding(.bottom, 22.h)
                    .opacity(buttonAppeared ? 1 : 0)
                    .offset(y: buttonAppeared ? 0 : 30)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: buttonAppeared)
                }
            }
    
            if viewModel.showResult {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                    .zIndex(1)
                    .allowsHitTesting(true)
                    .onTapGesture {
                        // Chặn tương tác với background
                    }
                
                ResultPopupView(
                    score: viewModel.resultScore,
                    highlight: viewModel.resultHighlight,
                    onConfirm: {
                        withAnimation(.easeInOut) {
                            viewModel.onConfirmResult()
                        }
                    }
                )
                .offset(y: -30.h)
                .padding(.horizontal, 28.w)
                .zIndex(10)
            }
            
            if viewModel.showCancelDialog {
                DialogView(
                    title: Localization.cancelLessonConfirm.localizedString,
                    primaryButtonTitle: Localization.confirm.localizedString,
                    primaryButtonTextColor: ColorDefine.blue19A4FA.color,
                    secondaryButtonTitle: Localization.cancel.localizedString,
                    secondaryButtonTextColor: ColorDefine.gray8D8D8D.color,
                    onPrimaryButtonTap: {
                        viewModel.onConfirmCancel(
                            currentProgressBinding: progress,
                            updateProgress: { newProgress in
                                progress = newProgress
                            },
                            hideTabbar: {
                                homeViewModel.hideTabbar = false
                            },
                            dismiss: {
                                parentViewModel.detailViewModel = nil
                                isPresent = false
                            }
                        )
                    },
                    onSecondaryButtonTap: {
                        withAnimation(.easeInOut) {
                            viewModel.onCancelDialog()
                        }
                    }
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation {
                headerAppeared = true
                videoAppeared = true
                descriptionAppeared = true
                buttonAppeared = true
            }
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                ColorDefine.blue201355.color,
                ColorDefine.blue100932.color
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .edgesIgnoringSafeArea(.all)
    }
    
    private var legacyStackTopInset: CGFloat {
        #if os(iOS)
        if #available(iOS 15.0, *) {
            return 0
        } else {
            return 66.h
        }
        #else
        return 0
        #endif
    }
}

#if DEBUG
struct LessonDetailView_Previews: PreviewProvider {
    @State static var progress: Double = 0.5
    static var previews: some View {
        let viewModel = LessonDetailViewModel(
            title: "Cách lấy hơi ",
            videoURL: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
            description: "Điểm tập tủng cho buổi tập này",
            focusPoints: [
                "Cách hít thở đúng cách",
                "Cách hít thở đúng cách",
                "Cách hít thở đúng cách",
                "Cách hít thở đúng cách"
            ],
            questions: [
                LessonQuestion(
                    id: 1,
                    question: "Câu hỏi mẫu 1",
                    options: ["Đáp án A", "Đáp án B", "Đáp án C", "Đáp án D"],
                    correctAnswerIndex: 1
                ),
                LessonQuestion(
                    id: 2,
                    question: "Câu hỏi mẫu 2",
                    options: ["Đáp án A", "Đáp án B", "Đáp án C", "Đáp án D"],
                    correctAnswerIndex: 2
                ),
                LessonQuestion(
                    id: 1,
                    question: "Câu hỏi mẫu 1",
                    options: ["Đáp án A", "Đáp án B", "Đáp án C", "Đáp án D"],
                    correctAnswerIndex: 1
                ),
                LessonQuestion(
                    id: 1,
                    question: "Câu hỏi mẫu 1",
                    options: ["Đáp án A", "Đáp án B", "Đáp án C", "Đáp án D"],
                    correctAnswerIndex: 1
                ),
                LessonQuestion(
                    id: 1,
                    question: "Câu hỏi mẫu 1",
                    options: ["Đáp án A", "Đáp án B", "Đáp án C", "Đáp án D"],
                    correctAnswerIndex: 1
                )
            ]
        )
        let homeViewModel = HomeViewModel()
        let parentViewModel = LessonViewModel()
        
        LessonDetailView(
            progress: $progress,
            isPresent: .constant(true),
            image: "lesson1"
        )
        .environmentObject(homeViewModel)
        .environmentObject(parentViewModel)
        .environmentObject(viewModel)
    }
}
#endif
