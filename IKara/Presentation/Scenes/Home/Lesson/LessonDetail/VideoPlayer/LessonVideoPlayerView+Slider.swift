//
//  LessonVideoPlayerView+Slider.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI

// MARK: - Slider
extension LessonVideoPlayerView {
    func sliderWithEndCaps() -> some View {
        ZStack(alignment: .center) {
            CustomVideoSlider(
                value: Binding(
                    get: { isSeeking ? seekTime : videoPlayerManager.currentTime },
                    set: { _ in }
                ),
                range: 0...max(videoPlayerManager.duration, 0.1),
                onSeekStart: {
                    // Set isSeeking = true để block time observer
                    isSeeking = true
                    seekTime = videoPlayerManager.currentTime
                    controlsVisibleStartPlaybackTime = nil
                    if !videoPlayerManager.showControls {
                        videoPlayerManager.showControls = true
                    }
                },
                onSeekChanged: { newValue in
                    // Chỉ update seekTime để hiển thị, KHÔNG update currentTime
                    // Việc update currentTime sẽ được thực hiện trong onSeekEnd
                    let clampedValue = min(max(newValue, 0), max(videoPlayerManager.duration, 0))
                    let roundedValue = round(clampedValue * 100) / 100
                    seekTime = roundedValue
                },
                onSeekEnd: { newValue in
                    // Clamp giá trị trong range và làm tròn để chính xác
                    let clampedValue = min(max(newValue, 0), max(videoPlayerManager.duration, 0))
                    // Làm tròn đến 0.01 giây để tránh lỗi floating point
                    let roundedValue = round(clampedValue * 100) / 100
                    
                    // Set flag để báo cho VideoPlayerView biết đây là user action
                    videoPlayerManager.shouldSeekFromBinding = true
                    // Update currentTime và trigger seek ngay lập tức
                    videoPlayerManager.currentTime = roundedValue
                    seekTime = roundedValue
                    
                    // Reset flag sau một khoảng thời gian ngắn để VideoPlayerView có thể check
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        self.videoPlayerManager.shouldSeekFromBinding = false
                    }
                    
                    // Reset isSeeking ngay để time observer có thể tiếp tục update
                    // Seek sẽ được thực hiện bởi VideoPlayerView thông qua binding update
                    DispatchQueue.main.async {
                        self.isSeeking = false
                        if !self.videoPlayerManager.isPlaying {
                            self.videoPlayerManager.isPlaying = true
                        }
                        if self.videoPlayerManager.showControls &&
                            !self.isLoading {
                            self.controlsVisibleStartPlaybackTime =
                                self.videoPlayerManager.currentTime
                        }
                    }
                }
            )
            .frame(height: 44.h) // hoặc cao hơn, ví dụ: 50
            .contentShape(Rectangle()) // đảm bảo touch trong toàn bộ vùng
        }
        .offset(y: 20.h)
    }
}
