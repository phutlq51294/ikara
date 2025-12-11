//
//  LessonQuestionsView.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI

struct LessonQuestionsView: View {
    let questions: [LessonQuestion]
    let onComplete: (Double) -> Void
    let onDismiss: () -> Void
    @Binding var showResult: Bool
    @Binding var resultScore: Int
    @Binding var resultHighlight: String

    @State var currentQuestionIndex = 0
    @State var selectedAnswers: [Int: Int] = [:]
    @State var revealedQuestionIndices: Set<Int> = []
    @State var correctAnswersCount = 0
    @State var score = 0
    @State var lockedQuestionIndices: Set<Int> = []
    @State var pendingAdvanceTasks: [Int: DispatchWorkItem] = [:]

    var body: some View {
        ZStack {
            if questions.isEmpty {
                emptyStateView
            } else {
                questionContent
                    .allowsHitTesting(!showResult)
                    .opacity(showResult ? 0.3 : 1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .edgesIgnoringSafeArea(.all)
        .animation(.easeInOut, value: currentQuestionIndex)
        .animation(.easeInOut, value: showResult)
    }
}

#if DEBUG
struct LessonQuestionsView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer()
            .previewLayout(.sizeThatFits)
    }

    private struct PreviewContainer: View {
        @State private var progress: Double = 0
        @State private var isPresented = true
        @State private var showResult = false
        @State private var resultScore = 0
        @State private var resultHighlight = ""
        private let questions = LessonQuestionsData.questions(forLesson: 1)

        var body: some View {
            VStack(spacing: 16.h) {
                if isPresented {
                    LessonQuestionsView(
                        questions: questions,
                        onComplete: { completion in
                            progress = completion
                        },
                        onDismiss: {
                            isPresented = false
                        },
                        showResult: $showResult,
                        resultScore: $resultScore,
                        resultHighlight: $resultHighlight
                    )
                    .padding(.top, 24.h)
                    .padding(.horizontal, 20.w)
                    .padding(.bottom, 40.h)
                    .transition(.move(edge: .bottom))
                } else {
                    Text(Localization.exitedPractice.localizedString)
                        .font(.roboto(.medium, size: 16.h))
                        .foregroundColor(.white)
                        .padding(.vertical, 60.h)
                }

                Text(String(format: Localization.lessonProgress.localizedString, Int(progress)))
                    .font(.roboto(.medium, size: 16.h))
                    .foregroundColor(.white)
                    .padding(.bottom, 24.h)
            }
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [
                        ColorDefine.blue201355.color,
                        ColorDefine.blue100932.color
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}
#endif
