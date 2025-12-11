import Foundation
import AVFoundation

class AVEnginePlayer {

	private let engine = AVAudioEngine()
	private let player = AVAudioPlayerNode()

	private var audioFile: AVAudioFile?

	private var displayLink: CADisplayLink?

	private var duration: Double = 0
	private var isPlaying = false

	private var lastStartFrame: AVAudioFramePosition = 0
	private var pauseFrame: AVAudioFramePosition = 0
	private var isFileScheduled = false

	var onTimeUpdate: ((Double) -> Void)?

	init() {
		setupEngine()
		startDisplayLink()
	}

	private func setupEngine() {
		let session = AVAudioSession.sharedInstance()
		try? session.setCategory(
			.playAndRecord,
			mode: .default,
			options: [.mixWithOthers, .defaultToSpeaker, .allowBluetooth]
		)
		try? session.setActive(true)

		engine.attach(player)
		engine.connect(player, to: engine.mainMixerNode, format: nil)

		do {
			try engine.start()
			print("🎧 AVEngine STARTED")
		} catch {
			print("❌ AVEngine failed:", error)
		}
	}

	// MARK: - LOAD
	func load(url: URL) {
		do {
			audioFile = try AVAudioFile(forReading: url)
			duration = audioFile?.duration ?? 0
			resetState()
		} catch {
			print("❌ load mp3 error:", error)
		}
	}

	private func resetState() {
		isFileScheduled = false
		isPlaying = false
		pauseFrame = 0
		lastStartFrame = 0
	}

	// MARK: - PLAY
	func play() {
		guard let file = audioFile else { return }

		if !isFileScheduled {
			// First time play
			schedulePlayback(startFrame: 0)
			isFileScheduled = true
		} else {
			// Resume play using pauseFrame
			schedulePlayback(startFrame: pauseFrame)
		}

		player.play()
		isPlaying = true
	}

	// MARK: - SCHEDULE
	private func schedulePlayback(startFrame: AVAudioFramePosition) {
		guard let file = audioFile else { return }

		player.stop()

		let length = file.length
		let start = max(0, min(startFrame, length))
		let framesLeft = AVAudioFrameCount(length - start)

		lastStartFrame = start

		player.scheduleSegment(
			file,
			startingFrame: start,
			frameCount: framesLeft,
			at: nil,
			completionHandler: nil
		)
	}

	// MARK: - PAUSE
	func pause() {
		guard let lastRenderTime = player.lastRenderTime,
			  let nodeTime = player.playerTime(forNodeTime: lastRenderTime) else {
			isPlaying = false
			return
		}

		pauseFrame = lastStartFrame + AVAudioFramePosition(nodeTime.sampleTime)

		player.pause()
		isPlaying = false
	}

	// MARK: - SEEK
	func seek(to seconds: Double) {
		guard let file = audioFile else { return }

		pauseFrame = AVAudioFramePosition(seconds * file.processingFormat.sampleRate)
		isFileScheduled = true        // Mark that file was scheduled before
		play()
	}

	var currentTime: Double {
		guard let lastRenderTime = player.lastRenderTime,
			  let nodeTime = player.playerTime(forNodeTime: lastRenderTime) else { return 0 }

		return Double(lastStartFrame + AVAudioFramePosition(nodeTime.sampleTime)) /
		(audioFile?.processingFormat.sampleRate ?? 1)
	}

	var totalDuration: Double { duration }

	// MARK: - DisplayLink
	private func startDisplayLink() {
		displayLink = CADisplayLink(target: self, selector: #selector(step))
		displayLink?.add(to: .main, forMode: .common)
	}

	@objc
	private func step() {
		guard isPlaying else { return }

		let currentTimeValue = currentTime

		if currentTimeValue >= duration - 0.02 {
			// Ngăn spam gọi khi đã chạm cuối
			isPlaying = false
			onTimeUpdate?(duration)
			return
		}
		onTimeUpdate?(currentTimeValue)
	}
}

private extension AVAudioFile {
	var duration: Double {
		Double(length) / fileFormat.sampleRate
	}
}
