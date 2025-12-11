//
//  PracticeStartButton.swift
//  IKara
//
//  Created by Admin on 18/11/25.
//

import SwiftUI

struct PracticeStartButton: View {
    let title: String
    let isLocked: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 20.w)
                    .fill(ColorDefine.blue180E44.color)
                    .frame(width: 119.w, height: 37.w)

				HStack(spacing: 0) {
					if isLocked {
						Img.icLock.image
							.resizable()
                            .frame(width: 14.w, height: 14.w)
							.foregroundColor(ColorDefine.gray7F7F7F.color)
                        Spacer().frame(width: 12.w)
						Text(Localization.locked.localizedString)
                            .font(.roboto(.regular, size: 16))
							.foregroundColor(ColorDefine.gray7F7F7F.color)
					} else {
						Img.icPlay.image
							.resizable()
                            .frame(width: 14.w, height: 14.w)
							.foregroundColor(.white)
                        Spacer().frame(width: 9.w)
						Text(title)
							.foregroundColor(.white)
							.font(.roboto(.regular, size: 16))
                            .kerning(-0.24.w)
					}
				}
                .frame( height: 20.w)
            }
        }
        .disabled(isLocked)
    }
}
