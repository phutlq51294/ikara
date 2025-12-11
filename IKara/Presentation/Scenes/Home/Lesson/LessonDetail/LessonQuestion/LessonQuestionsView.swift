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
    @Binding var showReviewScreen: Bool

    @State var currentQuestionIndex = 0
    @State var selectedAnswers: [Int: Int] = [:]
    @State var correctAnswersCount = 0
    @State var score = 0
    @State var isNavigating = false

    var body: some View {
        ZStack {
            if questions.isEmpty {
                emptyStateView
            } else if showReviewScreen {
                reviewScreen
                    .opacity(showResult ? 0.3 : 1)
            } else {
                questionContent
                    .allowsHitTesting(!showResult)
                    .opacity(showResult ? 0.3 : 1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeInOut, value: currentQuestionIndex)
        .animation(.easeInOut, value: showResult)
        .animation(.easeInOut, value: showReviewScreen)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var showResult = false
        @State private var resultScore = 0
        @State private var resultHighlight = ""
        @State private var showReviewScreen = false
        
        let sampleQuestions: [LessonQuestion] = [
            LessonQuestion(
                id: 1,
                question: "Đâu là cách phát âm đúng của từ 'Hello'?",
                options: [
                    "Hờ-ê-lô",
                    "Hê-lô",
                    "Hờ-ê-lờ-ô",
                    "Hê-lờ-ô"
                ],
                correctAnswerIndex: 1
            ),
            LessonQuestion(
                id: 2,
                question: "Trong tiếng Anh, nguyên âm nào được phát âm là /i:/?",
                options: [
                    "a",
                    "e",
                    "i",
                    "u"
                ],
                correctAnswerIndex: 2
            ),
            LessonQuestion(
                id: 3,
                question: "Từ nào có trọng âm rơi vào âm tiết thứ hai?",
                options: [
                    "English",
                    "America",
                    "Computer",
                    "Beautiful"
                ],
                correctAnswerIndex: 3
            )
        ]
        
        var body: some View {
            ZStack {
                LessonQuestionsView(
                    questions: sampleQuestions,
                    onComplete: { score in
                        print("Score: \(score)")
                    },
                    onDismiss: {
                        print("Dismissed")
                    },
                    showResult: $showResult,
                    resultScore: $resultScore,
                    resultHighlight: $resultHighlight,
                    showReviewScreen: $showReviewScreen
                )
            }
        }
    }
    
    return PreviewWrapper()
}
