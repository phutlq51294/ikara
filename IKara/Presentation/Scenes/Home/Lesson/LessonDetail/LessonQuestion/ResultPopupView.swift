//
//  ResultPopupView.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI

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
                .offset(y: 13.h)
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
                .offset(x: lineWidth, y: lineWidth)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: -lineWidth, y: 0)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: -lineWidth, y: lineWidth)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: 0, y: lineWidth)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: lineWidth, y: -lineWidth)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: 0, y: -lineWidth)
            Text(text)
                .font(font)
                .foregroundColor(color)
                .offset(x: -lineWidth, y: -lineWidth)
        }
    }
}

#if DEBUG
struct ResultPopupView_Previews: PreviewProvider {
    static var previews: some View {
        ResultPopupView(
            score: 100,
            highlight: Localization.perfectScoreMessage.localizedString,
            onConfirm: {}
        )
        .padding(24)
        .background(Color.black)
    }
}
#endif
