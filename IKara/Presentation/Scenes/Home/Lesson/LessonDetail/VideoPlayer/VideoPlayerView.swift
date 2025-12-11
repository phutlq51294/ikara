//
//  VideoPlayerView.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI
import AVKit

struct VideoPlayerView: UIViewRepresentable {
    let player: AVPlayer
    @Binding var isPlaying: Bool
    @Binding var currentTime: Double
    @Binding var duration: Double
    var shouldSeekFromBinding: () -> Bool = { false } // Closure để check flag từ VideoPlayerManager
    
    func makeCoordinator() -> Coordinator {
        Coordinator(
            currentTime: $currentTime,
            duration: $duration,
            isPlaying: $isPlaying
        )
    }
    
    func makeUIView(context: Context) -> UIView {
        // Cấu hình audio session một lần duy nhất
        if !context.coordinator.audioSessionConfigured {
            configureAudioSession(context: context)
        }
        
        let view = UIView()
        let playerLayer = AVPlayerLayer(player: player)
        view.backgroundColor = .black
        playerLayer.videoGravity = .resizeAspect
        view.layer.addSublayer(playerLayer)
        
        context.coordinator.player = player
        context.coordinator.playerLayer = playerLayer
        
        setupDurationObserver(player: player, context: context)
        setupTimeObserver(player: player, context: context)
        setupAppLifecycleObservers(context: context)
        setupPlayerRateObserver(player: player, context: context)
        
        return view
    }
    
    private func configureAudioSession(context: Context) {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            // Chỉ cấu hình nếu chưa đúng category
            if audioSession.category != .playback || audioSession.mode != .moviePlayback {
                try audioSession.setCategory(.playback, mode: .moviePlayback, options: [.mixWithOthers])
                try audioSession.setActive(true)
            }
            context.coordinator.audioSessionConfigured = true
        } catch {
            print("Failed to configure audio session: \(error.localizedDescription)")
        }
    }
    
    private func setupDurationObserver(player: AVPlayer, context: Context) {
        guard let playerItem = player.currentItem else { return }
        
        let coordinator = context.coordinator
        
        // Observe khi video kết thúc - tự động phát lại
        coordinator.endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { [weak coordinator] _ in
            guard let coordinator = coordinator else { return }
            player.seek(to: .zero) { finished in
                if finished {
                    player.play()
                    // Cập nhật binding để UI đồng bộ
                    DispatchQueue.main.async {
                        coordinator.isPlaying.wrappedValue = true
                        coordinator.currentTime.wrappedValue = 0
                    }
                }
            }
        }
        
        // Observe duration khi item ready
        let duration = playerItem.duration
        if duration.isNumeric {
            let durationSeconds = CMTimeGetSeconds(duration)
            if durationSeconds.isFinite && durationSeconds > 0 {
                DispatchQueue.main.async {
                    coordinator.duration.wrappedValue = durationSeconds
                }
            }
        }
        
        // Observe duration changes với block-based KVO
        coordinator.durationObserver = playerItem.observe(
            \.duration,
            options: [.new, .initial]
        ) { [weak coordinator] item, _ in
            guard let coordinator = coordinator else { return }
            let durationSeconds = CMTimeGetSeconds(item.duration)
            if durationSeconds.isFinite && durationSeconds > 0 {
                DispatchQueue.main.async {
                    coordinator.duration.wrappedValue = durationSeconds
                }
            }
        }
    }
    
    private func setupTimeObserver(player: AVPlayer, context: Context) {
        let interval = CMTime(seconds: 0.25, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        let coordinator = context.coordinator
        coordinator.timeObserver = player.addPeriodicTimeObserver(
            forInterval: interval,
            queue: .main
        ) { [weak coordinator] time in
            guard let coordinator = coordinator else { return }
            // Chỉ update currentTime nếu không đang seek và player đang chạy
            // Điều này tránh update khi player đã bị pause/cleanup
            if !coordinator.isSeeking && player.rate > 0 {
                let newTime = max(0, time.seconds)
                let currentTime = coordinator.currentTime.wrappedValue
                // Chỉ update nếu thay đổi >= 0.25 giây
                if abs(currentTime - newTime) >= 0.25 {
                    coordinator.currentTime.wrappedValue = newTime
                }
            }
            // Update duration nếu có thay đổi
            if let duration = player.currentItem?.duration {
                let durationSeconds = CMTimeGetSeconds(duration)
                if durationSeconds.isFinite && durationSeconds > 0 {
                    let currentDuration = coordinator.duration.wrappedValue
                    if abs(currentDuration - durationSeconds) > 0.1 {
                        coordinator.duration.wrappedValue = durationSeconds
                    }
                }
            }
        }
    }
    
    private func setupAppLifecycleObservers(context: Context) {
        let coordinator = context.coordinator
        
        // Observe khi app vào background hoặc resign active
        coordinator.willResignActiveObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak coordinator] _ in
            guard let coordinator = coordinator,
                  let player = coordinator.player else { return }
            // Nếu player đang phát, cập nhật binding để đồng bộ UI
            if player.rate > 0 {
                coordinator.isPlaying.wrappedValue = false
            }
        }
        
        coordinator.didEnterBackgroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak coordinator] _ in
            guard let coordinator = coordinator,
                  let player = coordinator.player else { return }
            // Đảm bảo UI đồng bộ khi vào background
            if player.rate > 0 {
                coordinator.isPlaying.wrappedValue = false
            }
        }
    }
    
    private func setupPlayerRateObserver(player: AVPlayer, context: Context) {
        let coordinator = context.coordinator
        
        // Observe player rate để đồng bộ khi player bị pause tự động
        coordinator.rateObserver = player.observe(
            \.rate,
            options: [.new]
        ) { [weak coordinator] observedPlayer, _ in
            guard let coordinator = coordinator else { return }
            // Chỉ cập nhật nếu rate thay đổi và không phải do user action
            // (tránh conflict với binding isPlaying)
            DispatchQueue.main.async {
                let currentIsPlaying = coordinator.isPlaying.wrappedValue
                let playerIsPlaying = observedPlayer.rate > 0
                
                // Nếu player bị pause nhưng binding vẫn là true, đồng bộ lại
                if !playerIsPlaying && currentIsPlaying {
                    coordinator.isPlaying.wrappedValue = false
                }
            }
        }
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        guard let playerLayer = context.coordinator.playerLayer,
              let player = context.coordinator.player else { return }
        
        // Chỉ update frame nếu thay đổi để tránh giật
        let newFrame = uiView.bounds
        if playerLayer.frame != newFrame {
            playerLayer.frame = newFrame
        }
        
        // Tránh update play/pause khi đang seek để không gây giật
        if !context.coordinator.isSeeking {
            // Update play/pause state
            if isPlaying {
                if player.rate == 0 {
                    player.play()
                }
            } else {
                if player.rate != 0 {
                    player.pause()
                }
            }
        }
        
        // Update seek position if needed - chỉ khi không đang seek
        // Chỉ seek khi binding được update từ user action (slider), không phải do toggle controls
        if !context.coordinator.isSeeking {
            let currentPlayerTime = CMTimeGetSeconds(player.currentTime())
            let timeDifference = currentTime - currentPlayerTime
            
            // Chỉ seek khi:
            // 1. Flag shouldSeekFromBinding được set (user action từ slider)
            // 2. Hoặc binding lớn hơn player time một khoảng đáng kể (> 0.3 giây) - user đang tua tới
            // 3. Hoặc khác biệt rất lớn về phía trước (> 1 giây) - có thể là seek từ code khác
            // KHÔNG seek khi binding nhỏ hơn player time (có thể là do toggle controls hoặc time observer update không đồng bộ)
            // Chỉ seek về phía trước, không seek về phía sau trừ khi flag được set
            let shouldSeek = shouldSeekFromBinding()
            if shouldSeek || 
               (timeDifference > 0.3) || 
               (timeDifference > 1.0) {
                // Reset flag trong VideoPlayerManager nếu có
                if shouldSeek {
                    // Flag sẽ được reset trong LessonVideoPlayerView sau khi seek
                }
                
                context.coordinator.isSeeking = true
                // Lưu lại thời điểm seek này để tránh completion cũ ghi đè currentTime mới
                let requestedTime = currentTime
                context.coordinator.lastSeekTime = requestedTime
                context.coordinator.lastSeekTimestamp = Date().timeIntervalSince1970
                
                // Sử dụng tolerance để tránh seek quá chính xác gây giật
                let seekTime = CMTime(seconds: requestedTime, preferredTimescale: 600)
                // Sử dụng tolerance nhỏ thay vì zero để mượt hơn
                let tolerance = CMTime(seconds: 0.1, preferredTimescale: 600)
                player.seek(to: seekTime, toleranceBefore: tolerance, toleranceAfter: tolerance) { finished in
                    DispatchQueue.main.async {
                        // Chỉ set isSeeking = false nếu seek này đã hoàn thành
                        if finished {
                            context.coordinator.isSeeking = false
                            // Chỉ update currentTime nếu seek này là seek mới nhất
                            if requestedTime == context.coordinator.lastSeekTime,
                               let newTime = player.currentItem?.currentTime() {
                                let actualTime = CMTimeGetSeconds(newTime)
                                context.coordinator.currentTime.wrappedValue = actualTime
                            }
                        }
                    }
                }
            }
        }
    }
    
    class Coordinator: NSObject {
        var currentTime: Binding<Double>
        var duration: Binding<Double>
        var isPlaying: Binding<Bool>
        var player: AVPlayer?
        var playerLayer: AVPlayerLayer?
        var timeObserver: Any?
        var durationObserver: NSKeyValueObservation?
        var endObserver: NSObjectProtocol?
        var willResignActiveObserver: NSObjectProtocol?
        var didEnterBackgroundObserver: NSObjectProtocol?
        var rateObserver: NSKeyValueObservation?
        var isSeeking = false
        var lastSeekTime: Double = 0
        var lastSeekTimestamp: TimeInterval = 0
        var audioSessionConfigured = false
        
        init(
            currentTime: Binding<Double>,
            duration: Binding<Double>,
            isPlaying: Binding<Bool>
        ) {
            self.currentTime = currentTime
            self.duration = duration
            self.isPlaying = isPlaying
            super.init()
        }
        
        func pausePlayer() {
            player?.pause()
        }
        
        func cleanup() {
            pausePlayer()
            if let timeObserver = timeObserver {
                player?.removeTimeObserver(timeObserver)
                self.timeObserver = nil
            }
            durationObserver?.invalidate()
            durationObserver = nil
            rateObserver?.invalidate()
            rateObserver = nil
            if let endObserver = endObserver {
                NotificationCenter.default.removeObserver(endObserver)
                self.endObserver = nil
            }
            if let willResignActiveObserver = willResignActiveObserver {
                NotificationCenter.default.removeObserver(willResignActiveObserver)
                self.willResignActiveObserver = nil
            }
            if let didEnterBackgroundObserver = didEnterBackgroundObserver {
                NotificationCenter.default.removeObserver(didEnterBackgroundObserver)
                self.didEnterBackgroundObserver = nil
            }
            playerLayer?.removeFromSuperlayer()
            playerLayer = nil
        }
        
        deinit {
            cleanup()
            NotificationCenter.default.removeObserver(self)
        }
    }
}
