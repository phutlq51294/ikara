import SwiftUI
import UIKit

extension LessonQuestionsView {
    var questionContent: some View {
        VStack(spacing: 0) {
            VStack(spacing: 28.h) {
                stepIndicator
                questionCard
                    .padding(.top, 1.h)
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.top, 1.h)
            
            Spacer()
            
            if hasSelectedAnswerForCurrentQuestion {
                if isLastQuestion {
                    completeButton
                        .padding(.bottom, 22.h)
                } else {
                    nextQuestionButton
                        .padding(.bottom, 22.h)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var questionCard: some View {
        VStack(alignment: .leading, spacing: 24.h) {
            VStack(alignment: .leading, spacing: 8.h) {
                if let question = currentQuestion {
                    Text(question.question)
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.leading, 12.w)
            .padding(.top, (-5.5).h)

            VStack(spacing: 14.h) {
                ForEach(optionsForCurrentQuestion.indices, id: \.self) { index in
                    optionRow(for: index)
                }
            }
            .padding(.top, (-2).h)
        }
        .padding(.top, 24.h)
        .padding(.bottom, 24.h)
        .padding(.horizontal, 24.w)
        .frame(width: 382.w)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(ColorDefine.purple29196B.color)
        )
    }

    var emptyStateView: some View {
        VStack(spacing: 20.h) {
            Text(Localization.noQuestionsForLesson.localizedString)
                .font(.roboto(.medium, size: 18.h))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            Button(action: {
                // Lưu progress trước khi dismiss
                let progress = calculateProgress()
                onComplete(progress)
                onDismiss()
            }) {
                Text(Localization.goBack.localizedString)
                    .font(.roboto(.medium, size: 16.h))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24.w)
                    .padding(.vertical, 12.h)
                    .background(ColorDefine.blue26FFFF.color)
                    .cornerRadius(16)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48.h)
    }
    var optionsForCurrentQuestion: [String] {
        currentQuestion?.options ?? []
    }
    
    var reviewScreen: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24.h) {
                    ForEach(questions.indices, id: \.self) { index in
                        reviewQuestionCard(for: index)
                    }
                }
                .padding(.horizontal, 20.w)
                .padding(.bottom, 20.h)
            }
            
            Button(action: {
                // Progress đã được lưu khi hoàn thành, chỉ cần dismiss
                onDismiss()
            }) {
                Text("Kết thúc")
                    .font(.roboto(.bold, size: 18.h))
                    .foregroundColor(.white)
                    .frame(width: 382.w, height: 50.h)
                    .background(ColorDefine.blue19A4FA.color)
                    .cornerRadius(5)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20.w)
            .padding(.bottom, 22.h)
        }
    }
    
    func reviewQuestionCard(for questionIndex: Int) -> some View {
        let question = questions[questionIndex]
        let selectedAnswer = selectedAnswers[questionIndex]
        let isCorrect = selectedAnswer == question.correctAnswerIndex
        
        return VStack(alignment: .leading, spacing: 24.h) {
            reviewQuestionHeaderWithText(
                questionIndex: questionIndex,
                questionText: question.question,
                isCorrect: isCorrect
            )
            .offset(x: -1.w)
            reviewQuestionOptions(
                question: question,
                selectedAnswer: selectedAnswer,
                isCorrect: isCorrect
            )
        }
        .padding(.top, 10.h)
        .padding(.bottom, 24.h)
        .padding(.horizontal, 24.w)
        .frame(width: 382.w)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(ColorDefine.purple29196B.color)
        )
    }
    
    private func reviewQuestionHeaderWithText(
        questionIndex: Int,
        questionText: String,
        isCorrect: Bool
    ) -> some View {
        HStack(alignment: .center, spacing: 12.w) {
            Text("\(questionIndex + 1)")
                .font(.roboto(.bold, size: 16.h))
                .foregroundColor(.white)
                .frame(width: 37.w, height: 37.h)
                .background(
                    Circle().fill(ColorDefine.purple672FE4.color)
                )
            
            Text(questionText)
                .font(.roboto(.bold, size: 18.h))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    private func reviewQuestionOptions(
        question: LessonQuestion,
        selectedAnswer: Int?,
        isCorrect: Bool
    ) -> some View {
        VStack(spacing: 14.h) {
            ForEach(question.options.indices, id: \.self) { optionIndex in
                reviewOptionRow(
                    option: question.options[optionIndex],
                    optionIndex: optionIndex,
                    isSelected: selectedAnswer == optionIndex,
                    isCorrectAnswer: optionIndex == question.correctAnswerIndex,
                    isQuestionCorrect: isCorrect
                )
            }
        }
        .padding(.top, (-9).h)
    }
    
    private func reviewOptionRow(
        option: String,
        optionIndex: Int,
        isSelected: Bool,
        isCorrectAnswer: Bool,
        isQuestionCorrect: Bool
    ) -> some View {
        let style = reviewOptionStyle(
            isSelected: isSelected,
            isCorrectAnswer: isCorrectAnswer,
            isQuestionCorrect: isQuestionCorrect
        )
        
        return HStack(alignment: .center, spacing: 6.w) {
            Text("\(optionLetter(for: optionIndex)).")
                .font(.roboto(.medium, size: 18.h))
                .foregroundColor(style.textColor)
            
            Text(option)
                .font(.roboto(.regular, size: 18.h))
                .foregroundColor(style.textColor)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: 310.w, alignment: .leading)
        }
        .padding(.leading, 11.5.w)
        .padding(.vertical, 12.h)
        .frame(width: 344.w, alignment: .leading)
        .frame(minHeight: 48.h, alignment: .center)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(style.backgroundColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(style.borderColor, lineWidth: 3)
        )
    }
    
    private struct ReviewOptionStyle {
        let textColor: Color
        let borderColor: Color
        let backgroundColor: Color
    }
    
    private func reviewOptionStyle(
        isSelected: Bool,
        isCorrectAnswer: Bool,
        isQuestionCorrect: Bool
    ) -> ReviewOptionStyle {
        if isQuestionCorrect {
            // Câu đúng: chữ xanh, viền xanh
            if isCorrectAnswer {
                return ReviewOptionStyle(
                    textColor: ColorDefine.green00D700.color,
                    borderColor: ColorDefine.green00D700.color,
                    backgroundColor: ColorDefine.purple352187.color
                )
            } else {
                return ReviewOptionStyle(
                    textColor: .white,
                    borderColor: ColorDefine.purple402E8A.color,
                    backgroundColor: ColorDefine.purple352187.color
                )
            }
        } else {
            // Câu sai
            if isSelected && !isCorrectAnswer {
                // Đáp án mình chọn sai: vòng đỏ, chữ đỏ
                return ReviewOptionStyle(
                    textColor: ColorDefine.redFF0000.color,
                    borderColor: ColorDefine.redFF0000.color,
                    backgroundColor: ColorDefine.purple352187.color
                )
            } else if isCorrectAnswer {
                // Đáp án đúng: viền xanh, chữ trắng
                return ReviewOptionStyle(
                    textColor: .white,
                    borderColor: ColorDefine.green00D700.color,
                    backgroundColor: ColorDefine.purple352187.color
                )
            } else {
                return ReviewOptionStyle(
                    textColor: .white,
                    borderColor: ColorDefine.purple402E8A.color,
                    backgroundColor: ColorDefine.purple352187.color
                )
            }
        }
    }

    private var stepIndicator: some View {
        HStack(spacing: 27.w) {
            ForEach(questions.indices, id: \.self) { index in
                Text("\(index + 1)")
                    .font(.roboto(.bold, size: 24.h))
                    .foregroundColor(stepTextColor(for: index))
                    .frame(width: 54.w, height: 54.h)
                    .background(
                        Circle().fill(stepBackgroundColor(for: index))
                    )
                    .overlay(
                        Circle()
                            .stroke(stepBorderColor(for: index), lineWidth: 2)
                    )
                    .opacity(questions.indices.contains(index) ? 1 : 0.5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
    
    private var nextQuestionButton: some View {
        Button(action: {
            moveToNextQuestion()
        }) {
            Text(Localization.nextQuestion.localizedString)
                .font(.roboto(.bold, size: 18.h))
                .foregroundColor(.white)
                .frame(width: 382.w, height: 50.h)
                .background(ColorDefine.blue19A4FA.color)
                .cornerRadius(5)
        }
        .buttonStyle(.plain)
        .disabled(isNavigating)
        .opacity(isNavigating ? 0.5 : 1)
        .transition(.opacity)
    }
    
    private var completeButton: some View {
        Button(action: {
            completeQuiz()
        }) {
            Text(Localization.complete.localizedString)
                .font(.roboto(.bold, size: 18.h))
                .foregroundColor(.white)
                .frame(width: 382.w, height: 50.h)
                .background(ColorDefine.blue19A4FA.color)
                .cornerRadius(5)
        }
        .buttonStyle(.plain)
        .transition(.opacity)
    }
    
    var hasSelectedAnswerForCurrentQuestion: Bool {
        guard let questionIndex = safeQuestionIndex else { return false }
        return selectedAnswers[questionIndex] != nil
    }
    
    var isLastQuestion: Bool {
        guard let questionIndex = safeQuestionIndex else { return false }
        return questionIndex == questions.count - 1
    }

    private var computedResultHighlight: String {
        switch score {
        case 100:
            return Localization.perfectScoreMessage.localizedString
        case 80...99:
            return Localization.goodScoreMessage.localizedString
        case 60...79:
            return Localization.averageScoreMessage.localizedString
        default:
            return Localization.needPracticeMessage.localizedString
        }
    }

    var currentQuestion: LessonQuestion? {
        guard let index = safeQuestionIndex else { return nil }
        return questions[index]
    }

    var safeQuestionIndex: Int? {
        guard !questions.isEmpty else { return nil }
        if questions.indices.contains(currentQuestionIndex) {
            return currentQuestionIndex
        }
        if currentQuestionIndex < 0 {
            return 0
        }
        if currentQuestionIndex >= questions.count {
            return questions.count - 1
        }
        return nil
    }

    var visibleQuestionIndex: Int {
        safeQuestionIndex ?? max(min(currentQuestionIndex, max(questions.count - 1, 0)), 0)
    }
}
