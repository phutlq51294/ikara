//
//  PitchRangeShortcutView.swift
//  IKara
//
//  Created by Codex on 16/02/2025.
//

import SwiftUI

struct PitchRangeShortcutView: View {
    var body: some View {
        HStack(spacing: 16.h) {
            
            Image(systemName: "waveform")
                .resizable()
                .scaledToFit()
                .frame(width: 40.h, height: 40.h)
                .foregroundColor(.white)
                .padding(12.h)
                .background(ColorDefine.blue19A4FA.color)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 8.h) {
                Text(Localization.measureVoiceRange.localizedString)
                    .font(.roboto(.medium, size: 18.h))
                    .foregroundColor(.black11111)
                Text(Localization.measureVoiceRangeDescription.localizedString)
                    .font(.roboto(.regular, size: 13.h))
                    .foregroundColor(.gray9D9D9D)
                    .lineLimit(2)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 16.h, weight: .semibold))
                .foregroundColor(.gray9D9D9D)
        }
        .padding(18.h)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(lineWidth: 1)
                .foregroundColor(.gray9D9D9D)
        )
    }
}

#if DEBUG
struct PitchRangeShortcutView_Previews: PreviewProvider {
    static var previews: some View {
        PitchRangeShortcutView()
            .padding()
            .background(Color(.white))
            .previewLayout(.sizeThatFits)
    }
}
#endif
