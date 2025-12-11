//
//  PracticeResultDialogView.swift
//  IKara
//
//  Created by Admin on 21/11/25.
//
import SwiftUI

struct PracticeResultDialogView: View {
	let score: Int
	let onRetry: () -> Void
	let onFinish: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			// Tiêu đề và mô tả
			Spacer().frame(height: 142.h)
			VStack(spacing: 0) {
				Text(Localization.practiceResultTitle.localizedString)
					.font(.roboto(.bold, size: 24.h))
					.lineSpacing(-2)
					.foregroundColor(.white)
				Spacer().frame(height: 7.h)
				Text(description)
					.font(.roboto(.regular, size: 16.h))
					.foregroundColor(.white)
			}
			Spacer().frame(height: 20.h)
			// Stars nếu điểm >= 25
			HStack(spacing: 4) {
				ForEach(0..<3, id: \.self) { index in
					ZStack {
						if index < stars {
							Img.icStarResultActive.image
								.fixedSize()
								.frame(width: 36.w, height: 36.w)
						} else {
							Img.icStarResultInactive.image
								.fixedSize()
								.frame(width: 36.w, height: 36.w)
						}
                    }.padding(.trailing, 14)
						.offset(x: index == 0 ? 12 : index == 2 ? -12 : 0)
				}
			}
			// Điểm số
			Spacer().frame(height: 6)
			ZStack {
				Img.practiceScoreBG.image
					.resizable()
					.scaledToFit()
					.frame(width: 344.w, height: 344.w)

				Text("\(score)")
					.font(.roboto(.black, size: 70.h))
					.foregroundColor(ColorDefine.blue26FFFF.color)
			}.offset(y: -38)
			Spacer()
			// Nút hành động
			VStack(spacing: 12) {
				if score >= 25 {
					Button(action: onRetry) {
						Text(Localization.restart.localizedString)
							.font(.roboto(.semiBold, size: 18.h))
							.lineSpacing(1)
							.foregroundColor(.white)
							.frame(maxWidth: .infinity)
							.frame(height: 50.h)
							.overlay(
								RoundedRectangle(cornerRadius: 5)
									.stroke(ColorDefine.blue19A4FA.color, lineWidth: 2)
							)
					}
					Button(action: onFinish) {
						Text(Localization.conclude.localizedString)
							.font(.roboto(.semiBold, size: 18.h))
							.lineSpacing(1)
							.foregroundColor(.white)
							.frame(maxWidth: .infinity)
							.frame(height: 50.h)
							.background(ColorDefine.blue19A4FA.color)
							.cornerRadius(5)
					}
				} else {
					Button(action: onRetry) {
						Text(Localization.restart.localizedString)
							.font(.roboto(.semiBold, size: 18.h))
							.lineSpacing(1)
							.foregroundColor(.white)
							.frame(maxWidth: .infinity)
							.frame(height: 50.h)
							.background(ColorDefine.blue19A4FA.color)
							.cornerRadius(5)
					}
				}
			}
			.padding(.horizontal, 36.w)
			Spacer().frame(height: 76.h)
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.background(
            Image(.practiceBackgroundResult)
                    .resizable()
                    .scaledToFill()
                    .edgesIgnoringSafeArea(.all)
		)
	}
}

extension PracticeResultDialogView {
	private var stars: Int {
		switch score {
		case 75...100: return 3
		case 50..<75: return 2
		case 25..<50: return 1
		default: return 0
		}
	}

	private var description: String {
		switch score {
		case 75...100: return Localization.practiceResult3.localizedString
		case 50..<75: return Localization.practiceResult2.localizedString
		case 25..<50: return Localization.practiceResult1.localizedString
		default: return Localization.practiceResult0.localizedString
		}
	}
}

// PracticeResultDialogView.swift (Preview & updated stars logic)

struct PracticeResultDialogView_Previews: PreviewProvider {
	static var previews: some View {
		Group {
			PracticeResultDialogView(score: 10, onRetry: {}, onFinish: {})
				.previewDisplayName("0 sao")

			PracticeResultDialogView(score: 30, onRetry: {}, onFinish: {})
				.previewDisplayName("1 sao")

			PracticeResultDialogView(score: 60, onRetry: {}, onFinish: {})
				.previewDisplayName("2 sao")

			PracticeResultDialogView(score: 95, onRetry: {}, onFinish: {})
				.previewDisplayName("3 sao")
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
	}
}
