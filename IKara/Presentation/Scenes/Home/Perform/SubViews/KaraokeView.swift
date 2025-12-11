//
//  KaraokeView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 26/11/25.
//

import SwiftUI

struct KaraokeView: View {
    @EnvironmentObject var viewModel: PerformAudioViewModel

    var body: some View {
        GeometryReader { geo in
            let pitch = viewModel.pitchRange
            let playheadX = geo.size.width * 278 / 896

            let state = KaraokeState(
                notes: viewModel.notes,
                hitInfos: viewModel.hitInfos,
                currentTime: viewModel.currentTime,
                currentPitch: viewModel.currentPitch,
                pixelsPerSecond: viewModel.pixelsPerSecond,
                playheadX: playheadX,
                pitchMin: pitch.min,
                pitchMax: pitch.max
            )

            ZStack(alignment: .topLeading) {
                KaraokeUIViewRepresentable(state: state)
                
                PitchDotView(
                    pitch: viewModel.currentPitch,
                    playheadX: playheadX,
                    containerHeight: geo.size.height,
                    pitchMin: pitch.min,
                    pitchMax: pitch.max
                )
            }
        }
    }
}
