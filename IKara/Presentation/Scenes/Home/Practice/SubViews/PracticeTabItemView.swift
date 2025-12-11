//
//  PracticeTabItemView.swift
//  IKara
//
//  Created by Admin on 18/11/25.
//

import SwiftUI

struct PracticeTabItemView: View {
    let title: String
    let backgroundImage: Image
    let score: Int
    let isLocked: Bool
    let onStartButtonTapped: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            backgroundImage
                .resizable()
                .scaledToFill()
				.frame(maxWidth: .infinity, alignment: .leading)
                .cornerRadius(16)

            PracticeStartButton(
                title: Localization.start.localizedString,
                isLocked: isLocked,
                onTap: onStartButtonTapped
            )
            .frame(maxWidth: .infinity, alignment: .leading)
			.padding(.leading, 19.w)
			.padding(.top, 123.w)

			if isLocked {
				Img.icPracticeMusicLock.image
					.frame(width: 97.w, height: 100.w)
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(.top, 23.w)
					.padding(.leading, 227.w)
			} else {
				Img.icPracticeMusic.image
					.frame(width: 97.w, height: 100.w)
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(.top, 23.w)
					.padding(.leading, 227.w)
			}

            StarRatingView(score: score)
                .frame(maxWidth: .infinity, alignment: .leading)
				.padding(.top, 137.w)
				.padding(.leading, 233.w)

			Text(title)
                .font(.roboto(.medium, size: 18.w))
                .kerning(-0.24.w)
				.lineSpacing(1)
				.foregroundColor(.white)
				.frame(maxWidth: .infinity, alignment: .leading)
				.padding(.top, 22.5.w)
				.padding(.leading, 19.w)
        }
		.frame(width: 382.w, height: 186.w)
        .onTapGesture {
            onStartButtonTapped()     
        }
    }
}
