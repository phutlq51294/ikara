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
    let useModernUI: Bool
    let onStartButtonTapped: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            // Glow background effect
            if useModernUI && !isLocked {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [ModernColors.electricPurple.opacity(0.4), ModernColors.neonBlue.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(maxWidth: .infinity)
                    .blur(radius: 25)
            }
            
            backgroundImage
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, alignment: .leading)
                .cornerRadius(useModernUI ? 24 : 16)
                .overlay(
                    useModernUI ?
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                colors: isLocked ?
                                    [Color.gray.opacity(0.3), Color.gray.opacity(0.2)] :
                                    [ModernColors.cosmicPurple.opacity(0.6), ModernColors.neonBlue.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                    : nil
                )
                .shadow(
                    color: useModernUI && !isLocked ? ModernColors.electricPurple.opacity(0.4) : .clear,
                    radius: useModernUI ? 20 : 0,
                    y: useModernUI ? 10 : 0
                )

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
