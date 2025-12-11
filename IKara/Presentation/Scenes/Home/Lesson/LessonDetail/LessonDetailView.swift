import SwiftUI
import AVKit

struct LessonDetailView: View {
    @Binding var progress: Double
    @Binding var isPresent: Bool
    let image: String
    @EnvironmentObject var homeViewModel: HomeViewModel
    @EnvironmentObject var viewModel: LessonDetailViewModel
    @EnvironmentObject var parentViewModel: LessonViewModel
    
    var body: some View {
        ZStack {
            backgroundGradient
            
            VStack(spacing: 0) {
                // Header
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
                            Img.icBackWhite.image
                                .resizable()
                                .frame(width: 18.w, height: 18.w)
                                .foregroundColor(.white)
                                .padding()
                        }
                        .offset(x: (-5).w, y: -1.h)
                        .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(.top, 1.h)
                .animation(.easeInOut, value: viewModel.showReviewScreen)
                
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
                    // Video Player
                    LessonVideoPlayerView(
                        videoURL: viewModel.videoURL,
                        videoPlayerManager: viewModel.videoPlayerManager
                    )
                    .padding(.top, 6.5.h)
                    .frame(maxWidth: .infinity, maxHeight: 227.w, alignment: .topLeading)
                    
                    // Description Card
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
                        RoundedRectangle(cornerRadius: 10)
                            .fill(ColorDefine.purple2F1E73.color)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.85), lineWidth: 1)
                    )
                    .padding(.horizontal, 16.w)
                    .padding(.top, 33.h)
                    
                    Spacer()
                    // Answer Questions Button
                    Button(action: {
                        withAnimation(.easeInOut) {
                            viewModel.onAnswerQuestions()
                        }
                    }) {
                        Text(Localization.answerQuestions.localizedString)
                            .font(.roboto(.bold, size: 18.h))
                            .foregroundColor(.white)
                            .frame(width: 382.w, height: 50.h)
                            .background(ColorDefine.blue19A4FA.color)
                            .cornerRadius(5)
                    }
                    .padding(.bottom, 22.h)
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
