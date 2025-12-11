//
//  PitchGaugeView+Preview.swift
//  IKara
//
//  Created by Codex on 19/02/2025.
//

import SwiftUI

#if DEBUG
struct PitchGaugeView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            PitchGaugeView(
                voiceType: .male,
                currentNote: PitchNote(midi: 60, frequency: 261.6),
                lowestNote: PitchNote(midi: 52, frequency: 164.8),
                highestNote: PitchNote(midi: 100, frequency: 523.2),
                phase: .completed
            )
            .frame(width: 414, height: 896)
            .previewDisplayName("Giọng Nam")

            PitchGaugeView(
                voiceType: .female,
                currentNote: nil,
                lowestNote: nil,
                highestNote: nil,
                phase: .measuring
            )
            .frame(width: 414, height: 896)
            .previewDisplayName("Chưa có dữ liệu")
        }
        .background(Color(red: 0.11, green: 0.09, blue: 0.33))
        .previewLayout(.sizeThatFits)
    }
}
#endif
