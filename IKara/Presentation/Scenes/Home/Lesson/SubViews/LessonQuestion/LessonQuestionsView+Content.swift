import SwiftUI
import UIKit

extension LessonQuestionsView {
    var questionContent: some View {
        VStack(spacing: 28.h) {
            stepIndicator
            questionCard
                .padding(.top, 1.h)
            if isAllQuestionsAnswered {
            submitButton
            .padding(.top, 124.h)
            }
        }
    }

    var questionCard: some View {
        VStack(alignment: .leading, spacing: 24.h) {
            VStack(alignment: .leading, spacing: 8.h) {
                if let question = currentQuestion {
                    Text(question.question)
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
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

    var resultOverlay: some View {
        resultPopup
            .padding(.horizontal, 28.w)
            .compositingGroup()
    }

    var resultPopup: some View {
        ResultPopupView(
            score: score,
            highlight: computedResultHighlight,
            onConfirm: confirmResult
        )
    }

    var emptyStateView: some View {
        VStack(spacing: 20.h) {
            Text(Localization.noQuestionsForLesson.localizedString)
                .font(.roboto(.medium, size: 18.h))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            Button(action: {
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

    var completionPercentage: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(correctAnswersCount) / Double(questions.count) * 100
    }

    var isAllQuestionsAnswered: Bool {
        questions.indices.allSatisfy { selectedAnswers[$0] != nil }
    }

    private var submitButton: some View {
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

    private var stepIndicator: some View {
        HStack(spacing: 27.w) {
            ForEach(questions.indices, id: \.self) { index in
                Button(action: {
                    withAnimation(.easeInOut) {
                        currentQuestionIndex = index
                    }
                }) {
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
                }
                .buttonStyle(.plain)
                .opacity(questions.indices.contains(index) ? 1 : 0.5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var backButton: some View {
        Button(action: {
            withAnimation(.easeInOut) {
                onDismiss()
            }
        }) {
            Text(Localization.backToLesson.localizedString)
                .font(.roboto(.medium, size: 16.h))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52.h)
                .background(Color.white.opacity(0.12))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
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

    private var resultDescription: String {
        String(format: Localization.completedQuestionsMessage.localizedString, score)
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

struct ResultPopupView: View {
    let score: Int
    let highlight: String
    let onConfirm: () -> Void

    var body: some View {
        ZStack {
            backgroundImage

            VStack(spacing: 24.h) {
                VStack(spacing: 12.h) {
                    scoreText

                    Text(highlight)
                        .font(.roboto(.regular, size: 14.h))
                        .foregroundColor(ColorDefine.gray9D9D9D.color)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, highlightHorizontalPadding)
                        .frame(height: 34.h)
                        .offset(y: 12.h)
                }
                .padding(.top, 76.h)

                Button(action: {
                    onConfirm()
                }) {
                    Text(Localization.confirm.localizedString)
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
                        .frame(width: buttonWidth, height: 40.h)
                        .background(ColorDefine.blue19A4FA.color)
                        .cornerRadius(22)
                }
                .buttonStyle(.plain)
                .offset(y: 14.h)
            }
        }
        .frame(width: popupWidth, height: popupHeight)
    }

    private var scoreText: some View {
        Text("\(score)")
            .font(scoreFont)
            .foregroundColor(.clear)
            .overlay(
                StrokeText(
                    text: "\(score)",
                    font: scoreFont,
                    color: scoreStrokeColor,
                    lineWidth: strokeWidth
                )
            )
            .overlay(
                scoreGradient
                    .mask(
                        Text("\(score)")
                            .font(scoreFont)
                    )
            )
    }

    private var scoreGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 255 / 255, green: 236 / 255, blue: 99 / 255),
                Color(red: 228 / 255, green: 161 / 255, blue: 26 / 255)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var scoreFont: Font {
        .roboto(.bold, size: 100.h)
    }

    private var scoreStrokeColor: Color {
        ColorDefine.goldEBA550.color
    }

    private var strokeWidth: CGFloat {
        2
    }

    private var backgroundImage: some View {
        Image("PopupBackGround")
            .resizable()
            .scaledToFill()
            .frame(width: popupWidth, height: popupHeight)
            .clipped()
    }

    private var popupWidth: CGFloat {
        290.h
    }

    private var popupHeight: CGFloat {
        380.h
    }

    private var buttonWidth: CGFloat {
        158
    }

    private var highlightHorizontalPadding: CGFloat {
        19
    }
}

private struct StrokeText: View {
    let text: String
    let font: Font
    let color: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: lineWidth, y: 0)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: -lineWidth, y: 0)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: 0, y: lineWidth)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: 0, y: -lineWidth)
        }
    }
}

struct ResultPopupView_Previews: PreviewProvider {
    static var previews: some View {
        ResultPopupView(
            score: 80,
            highlight: Localization.perfectScoreMessage.localizedString,
            onConfirm: {}
        )
        .padding(24)
        .background(Color.black)
    }
}
