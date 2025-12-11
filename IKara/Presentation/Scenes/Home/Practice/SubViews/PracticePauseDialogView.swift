//
//  PracticePauseDialogView.swift
//  IKara
//
//  Created by Admin on 26/11/25.
//

import SwiftUI

struct PracticePauseDialogView: View {
	let onContinues: () -> Void
	let onRetry: () -> Void
	let onFinish: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			// Tiêu đề và mô tả
			Spacer()
			// Nút hành động
			VStack(spacing: 30) {
				Button(action: onContinues) {
					Text(Localization.onboardingContinue.localizedString)
						.font(.roboto(.medium, size: 16.h))
						.lineSpacing(2)
						.foregroundColor(.white)
						.frame(maxWidth: .infinity)
						.frame(height: 52.h)
						.background(ColorDefine.blue19A4FA.color)
						.cornerRadius(15)
				}

				Button(action: onRetry) {
					Text(Localization.restart.localizedString)
						.font(.roboto(.medium, size: 16.h))
						.lineSpacing(2)
						.foregroundColor(.white)
						.frame(maxWidth: .infinity)
						.frame(height: 52.h)
						.overlay(
							RoundedRectangle(cornerRadius: 15)
								.stroke(ColorDefine.blue19A4FA.color, lineWidth: 3)
						)
				}

				Button(action: onFinish) {
					Text(Localization.conclude.localizedString)
						.font(.roboto(.medium, size: 16.h))
						.lineSpacing(2)
						.foregroundColor(.white)
						.frame(maxWidth: .infinity)
						.frame(height: 52.h)
						.overlay(
							RoundedRectangle(cornerRadius: 15)
								.stroke(ColorDefine.blue19A4FA.color, lineWidth: 3)
						)
				}
			}
			.padding(.horizontal, 40.w)
			Spacer()
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.edgesIgnoringSafeArea(.all)
	}
}
