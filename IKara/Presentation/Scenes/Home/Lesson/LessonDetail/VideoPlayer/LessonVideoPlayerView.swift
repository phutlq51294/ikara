//
//  LessonVideoPlayerView.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI
import AVKit

struct LessonVideoPlayerView: View {
    let videoURL: String
    @ObservedObject var videoPlayerManager: VideoPlayerManager
    
    @State var isSeeking = false
    @State var seekTime: Double = 0
    @State var isLoading = true
    @State var controlsVisibleStartPlaybackTime: Double?
    @State private var statusObserver: NSKeyValueObservation?
    
    // Tự động phát video khi đã load xong ở lần phát đầu tiên
    private func startPlaybackIfNeeded() {
        DispatchQueue.main.async {
            if self.videoPlayerManager.currentTime == 0,
               !self.videoPlayerManager.isPlaying {
                self.videoPlayerManager.isPlaying = true
            }
        }
    }
    
    var body: some View {
        if let url = URL(string: videoURL), !videoURL.isEmpty {
            videoPlayerView(url: url)
                .frame(height: 227.w)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Color.black
                .frame(height: 227.w)
                .cornerRadius(0)
        }
    }
    
    @ViewBuilder
    private func videoPlayerView(url: URL) -> some View {
        let player = obtainSharedPlayer(for: url)
        
        ZStack {
            VideoPlayerView(
                player: player,
                isPlaying: $videoPlayerManager.isPlaying,
                currentTime: $videoPlayerManager.currentTime,
                duration: $videoPlayerManager.duration,
                shouldSeekFromBinding: { videoPlayerManager.shouldSeekFromBinding }
            )
            .id(url.absoluteString) // Stable ID để tránh re-render không cần thiết
            .frame(height: 227.w)
            .cornerRadius(0)
            .background(Color.black)
            .allowsHitTesting(false) // Tắt hit testing để tránh conflict với tap gesture
            
            playPauseButtonOverlay()
            videoControlsOverlay()
            timerDisplay()
            seekTimeOverlay()
            loadingOverlay()
        }
        .contentShape(Rectangle()) // Đảm bảo toàn bộ vùng có thể tap
        .onTapGesture {
            if !isSeeking {
                handleVideoTap()
            }
        }
        .onAppear {
            setupLoadingObserver(player: player)
        }
        .onDisappear {
            statusObserver?.invalidate()
            DispatchQueue.main.async {
                statusObserver = nil
            }
        }
        .onValueChanged(of: videoPlayerManager.sharedPlayer) { newPlayer in
            if let newPlayer = newPlayer {
                setupLoadingObserver(player: newPlayer)
            }
        }
        .onValueChanged(of: videoPlayerManager.duration) { newDuration in
            handleDurationChanged(newDuration)
        }
        .onValueChanged(of: videoPlayerManager.currentTime) { newTime in
            handleCurrentTimeChanged(newTime)
        }
        .onValueChanged(of: videoPlayerManager.isPlaying) { isPlaying in
            handlePlayingStateChanged(isPlaying)
        }
    }
    
    private func handleDurationChanged(_ newDuration: Double) {
        if newDuration > 0 {
            DispatchQueue.main.async {
                self.isLoading = false
                self.startPlaybackIfNeeded()
            }
        }
    }
    
    private func handleCurrentTimeChanged(_ newTime: Double) {
        DispatchQueue.main.async {
            if !self.videoPlayerManager.showControls || self.isSeeking || self.isLoading ||
                !self.videoPlayerManager.isPlaying {
                self.controlsVisibleStartPlaybackTime = nil
            } else {
                if let startTime = self.controlsVisibleStartPlaybackTime {
                    if newTime - startTime >= 3 {
                        self.controlsVisibleStartPlaybackTime = nil
                        self.videoPlayerManager.showControls = false
                    }
                } else {
                    self.controlsVisibleStartPlaybackTime = newTime
                }
            }
        }
    }
    
    private func handlePlayingStateChanged(_ isPlaying: Bool) {
        DispatchQueue.main.async {
            if !isPlaying {
                self.controlsVisibleStartPlaybackTime = nil
            } else if self.videoPlayerManager.showControls &&
                        !self.isSeeking &&
                        !self.isLoading {
                self.controlsVisibleStartPlaybackTime = self.videoPlayerManager.currentTime
            }
        }
    }
    
    private func obtainSharedPlayer(for url: URL) -> AVPlayer {
        if let existingPlayer = videoPlayerManager.sharedPlayer,
        let asset = existingPlayer.currentItem?.asset as? AVURLAsset,
        asset.url == url {
            // Nếu player đã tồn tại và có duration, không cần loading
            // Wrap trong async để tránh modify state trong quá trình render
            if videoPlayerManager.duration > 0 {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.startPlaybackIfNeeded()
                }
            }
            return existingPlayer
        }
        let newPlayer = AVPlayer(url: url)
        DispatchQueue.main.async {
            self.videoPlayerManager.sharedPlayer = newPlayer
            self.videoPlayerManager.isPlaying = false
            self.videoPlayerManager.currentTime = 0
            self.videoPlayerManager.duration = 0
            self.isLoading = true
            self.controlsVisibleStartPlaybackTime = nil
        }
        return newPlayer
    }
    
    private func setupLoadingObserver(player: AVPlayer) {
        // Cleanup observer cũ nếu có
        statusObserver?.invalidate()
        
        guard let playerItem = player.currentItem else {
            DispatchQueue.main.async {
                self.isLoading = true
            }
            return
        }
        
        // Kiểm tra status hiện tại - wrap trong async
        DispatchQueue.main.async {
            self.updateLoadingState(playerItem: playerItem)
        }
        
        // Observe status changes
        statusObserver = playerItem.observe(\.status, options: [.new]) { item, _ in
            DispatchQueue.main.async {
                self.updateLoadingState(playerItem: item)
            }
        }
    }
    
    private func updateLoadingState(playerItem: AVPlayerItem) {
        switch playerItem.status {
        case .unknown:
            isLoading = true
        case .readyToPlay:
            // Kiểm tra xem đã có duration chưa
            let durationSeconds = CMTimeGetSeconds(playerItem.duration)
            isLoading = !(durationSeconds.isFinite && durationSeconds > 0)
        case .failed:
            isLoading = false
        @unknown default:
            isLoading = true
        }
    }
    
    func formatTime(_ time: Double) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private func handleVideoTap() {
        // Chỉ toggle showControls, không ảnh hưởng đến player state
        // Bỏ animation để ẩn/hiện tức thì
        if videoPlayerManager.showControls {
            videoPlayerManager.showControls = false
            controlsVisibleStartPlaybackTime = nil
        } else {
            videoPlayerManager.showControls = true
            if videoPlayerManager.isPlaying &&
                !isLoading &&
                !isSeeking {
                controlsVisibleStartPlaybackTime = videoPlayerManager.currentTime
            }
        }
    }
}
