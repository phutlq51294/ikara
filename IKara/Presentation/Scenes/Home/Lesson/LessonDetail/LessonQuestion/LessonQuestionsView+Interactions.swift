import SwiftUI

extension LessonQuestionsView {
    func optionRow(for optionIndex: Int) -> some View {
        let optionText = optionsForCurrentQuestion[optionIndex]
        let letter = optionLetter(for: optionIndex)
        let style = optionStyle(for: optionIndex)

        return Button(action: {
            selectOption(at: optionIndex)
        }) {
            HStack(alignment: .center, spacing: 6.w) {
                Text("\(letter).")
                    .font(.roboto(.medium, size: 18.h))
                    .foregroundColor(style.prefixColor)

                Text(optionText)
                    .font(.roboto(.regular, size: 18.h))
                    .foregroundColor(style.textColor)
                    .multilineTextAlignment(.leading)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 310.w, alignment: .leading)
            }
            .padding(.leading, 11.5.w)
            .padding(.vertical, 12.h)
            .frame(width: 344.w, alignment: .leading)
            .frame(minHeight: 48.h, alignment: .center)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(style.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(style.border, lineWidth: style.borderWidth)
            )
        }
        .buttonStyle(.plain)
    }

    private func optionStyle(for optionIndex: Int) -> OptionVisualStyle {
        guard let questionIndex = safeQuestionIndex else {
            return .default
        }

        let selectedIndex = selectedAnswers[questionIndex]
        let isSelected = selectedIndex == optionIndex

        if isSelected {
            return OptionVisualStyle(
                background: ColorDefine.purple352187.color,
                border: ColorDefine.purple672FE4.color,
                borderWidth: 3,
                prefixColor: .white,
                textColor: .white
            )
        }

        return .default
    }

    func selectOption(at optionIndex: Int) {
        guard let questionIndex = safeQuestionIndex else { return }
        selectedAnswers[questionIndex] = optionIndex
        // Tự động cập nhật progress khi chọn đáp án
        let progress = calculateProgress()
        onComplete(progress)
    }
    
    func moveToNextQuestion() {
        // Ngăn spam click - chỉ cho phép bấm 1 lần
        guard !isNavigating else { return }
        guard let questionIndex = safeQuestionIndex else { return }
        guard questionIndex < questions.count - 1 else { return }
        
        // Đánh dấu đang navigate để ngăn spam click
        isNavigating = true
        
        // Lưu progress khi chuyển câu (cập nhật progress theo số câu đã trả lời)
        let progress = calculateProgress()
        onComplete(progress)
        
        withAnimation(.easeInOut) {
            currentQuestionIndex = questionIndex + 1
        }
        
        // Reset flag sau khi animation hoàn tất
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isNavigating = false
        }
    }

    func calculateResult() {
        correctAnswersCount = questions.enumerated().reduce(into: 0) { partialResult, pair in
            let (index, question) = pair
            if selectedAnswers[index] == question.correctAnswerIndex {
                partialResult += 1
            }
        }

        guard !questions.isEmpty else {
            score = 0
            return
        }

        let percentage = Double(correctAnswersCount) / Double(questions.count) * 100
        score = Int(min(max(percentage, 0), 100).rounded())
    }
    
    // Tính progress dựa trên số câu đã trả lời (không phải điểm)
    func calculateProgress() -> Double {
        guard !questions.isEmpty else { return 0 }
        let answeredCount = questions.indices.filter { selectedAnswers[$0] != nil }.count
        return Double(answeredCount) / Double(questions.count) * 100
    }

    var isAllQuestionsAnswered: Bool {
        questions.indices.allSatisfy { selectedAnswers[$0] != nil }
    }
    
    func completeQuiz() {
        guard isAllQuestionsAnswered else { return }
        calculateResult()
        resultScore = score
        let highlightText: String
        switch score {
        case 100:
            highlightText = Localization.perfectScoreMessage.localizedString
        case 80...99:
            highlightText = Localization.goodScoreMessage.localizedString
        case 60...79:
            highlightText = Localization.averageScoreMessage.localizedString
        default:
            highlightText = Localization.needPracticeMessage.localizedString
        }
        resultHighlight = highlightText
        
        // Tính progress dựa trên số câu đã trả lời (100% vì đã trả lời hết)
        let progress = calculateProgress()
        
        // Hiển thị popup và mở review screen cùng lúc
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            showResult = true
            showReviewScreen = true
        }
        onComplete(progress)
    }

    func confirmResult() {
        // Tính progress dựa trên số câu đã trả lời (100% vì đã trả lời hết)
        let progress = calculateProgress()
        onComplete(progress)
        
        // Đóng popup
        withAnimation(.easeInOut) {
            showResult = false
        }
        
        // Mở review screen sau khi popup đóng
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut) {
                showReviewScreen = true
            }
        }
    }

    func optionLetter(for index: Int) -> String {
        guard let scalar = UnicodeScalar(65 + index) else { return "" }
        return String(scalar)
    }

    func stepBackgroundColor(for index: Int) -> Color {
        if index == visibleQuestionIndex {
            return ColorDefine.purple672FE4.color
        }
        if selectedAnswers[index] != nil {
            return ColorDefine.purple672FE4.color
        }
        return ColorDefine.purple29196B.color
    }

    func stepTextColor(for index: Int) -> Color {
        .white
    }

    func stepBorderColor(for index: Int) -> Color {
        if index == visibleQuestionIndex {
            return ColorDefine.purple672FE4.color
        }
        if selectedAnswers[index] != nil {
            return ColorDefine.purple672FE4.color
        }
        return ColorDefine.purple402E8A.color
    }
}

private struct OptionVisualStyle {
    let background: Color
    let border: Color
    let borderWidth: CGFloat
    let prefixColor: Color
    let textColor: Color

    static let `default` = OptionVisualStyle(
        background: ColorDefine.purple352187.color,
        border: ColorDefine.purple402E8A.color,
        borderWidth: 2,
        prefixColor: .white,
        textColor: .white
    )
}
