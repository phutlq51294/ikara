//
//  LessonVideoPlayerView+Overlays.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI

// MARK: - Overlay Views
extension LessonVideoPlayerView {
    @ViewBuilder
    func playPauseButtonOverlay() -> some View {
        // Ẩn nút play khi đang loading
        if !isLoading && (!videoPlayerManager.isPlaying || videoPlayerManager.showControls) {
            Button(action: {
                videoPlayerManager.isPlaying.toggle()
            }) {
                (videoPlayerManager.isPlaying ? Img.icPauseVideo.image : Img.icPlayVideo.image)
                    .frame(width: 60.w, height: 60.h)
            }
            .opacity(videoPlayerManager.showControls ? 1 : 0.6)
            .transaction { $0.animation = nil }
        }
    }
    
    @ViewBuilder
    func videoControlsOverlay() -> some View {
        // Luôn hiển thị controls khi đang seek, hoặc khi showControls = true
        if videoPlayerManager.showControls && !isLoading {
            VStack {
                Spacer()
                videoControlsBar()
            }
            .transaction { $0.animation = nil }
        }
    }
    
    func videoControlsBar() -> some View {
        sliderWithEndCaps()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.5)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
    }
    
    @ViewBuilder
    func timerDisplay() -> some View {
        if videoPlayerManager.showControls && !isSeeking && !isLoading {
            VStack {
                Spacer()
                HStack {
                    Text("\(formatTime(videoPlayerManager.currentTime)) / \(formatTime(videoPlayerManager.duration))")
                        .font(.system(size: 12.h))
                        .foregroundColor(.white)
                        .padding(.leading, 16.w)
                    Spacer()
                }
            }
            .padding(.bottom, 15.h)
            .transaction { $0.animation = nil }
        }
    }
    
    @ViewBuilder
    func seekTimeOverlay() -> some View {
        if isSeeking {
            VStack {
                Spacer()
                Text(formatTime(seekTime))
                    .font(.system(size: 12.h, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 43.h, height: 19.h)
                    .multilineTextAlignment(.center)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(hex: 0x313131, alpha: 0.7))
                    )
                Spacer()
                    .frame(height: 15.h)
            }
        }
    }
    
    @ViewBuilder
    func loadingOverlay() -> some View {
        if isLoading {
            ZStack {
                Color.black.opacity(0.3)
                LoadingView()
            }
        }
    }
}
