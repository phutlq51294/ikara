//
//  AudioKitRecorder.swift
//  IKara
//
//  Created by Tuấn Anh Lê on 11/10/25.
//

import Foundation
import AudioKit
#if !targetEnvironment(simulator)
import SoundpipeAudioKit
#endif
import AVFAudio

public protocol AudioKitRecorderDelegate: AnyObject {
    func onMidi(_ midi: Int)
	func onPitch(_ hz: Double)
    func onVolume(_ volume: Double)
}

public class AudioKitRecorder: NSObject {
    public weak var delegate: AudioKitRecorderDelegate?
    public weak var delegatePractice: AudioKitRecorderPracticeDelegate?
    public let minimumAmplitude: Double = 0.2
    public let amplitudeGateThreshold: Double = 0.06
    public let amplitudeSustainDuration: TimeInterval = 0.20
    public let midiHoldDuration: TimeInterval = 0.2
    public let midiStabilityTolerance: Int = 1
    public let anomalyFrequencyThreshold: Double = 600.0 // Tăng từ 420Hz lên 600Hz để không filter giọng hợp lệ (MIDI 70-71 ~ 466-494Hz)
    public let anomalyJumpSemitones: Int = 12
    public let minimumAcceptedFrequency: Double = 50.0

    public var amplitudeGateStart: TimeInterval?
    public var isAmplitudeGateUnlocked = false
    public var lastAcceptedAmplitude: Double?
    var lastStableMidi: Int?
    var midiCandidate: (value: Int, start: TimeInterval)?
    
    public var mixer: Mixer?
    public var micMixer: Mixer?
    public var vocalMixer: Mixer?
    #if !targetEnvironment(simulator)
    public var pitchTap: PitchTap?
    #endif
    public var engine: AudioKit.AudioEngine?
    public var silencer: Mixer?
    public var rawData: RawDataTap?
    
    public var appleSampler: AppleSampler?
    public var playAudio: CustomRawPlayer?

    public var maxCurrentVolume: Int? = 0
    public var hasHeadset: Bool = false
    public var isBluetoothHeadset: Bool = false
    
    // 🔹 MIDI range để giới hạn processPitchTapForOctave4
    var midiRange: (min: Int, max: Int)? // Range quy về %12
    var midiRangeAbsolute: (min: Int, max: Int)? // Range tuyệt đối (không quy về %12)

    public let rhythmQueue = DispatchQueue(label: "com.ikara.rhythm.queue")
    public let praticeQueue = DispatchQueue(label: "com.ikara.pratice.queue")

    override init() {
        super.init()
		NotificationCenter.default.addObserver(
			forName: AVAudioSession.routeChangeNotification,
			object: nil,
			queue: .main
		) { [weak self] _ in
			self?.checkHeadset()
		}
        DispatchQueue.main.async {
            self.initPermision()
			self.checkHeadset()
        }
    }

    func initPermision() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            Settings.sampleRate = audioSession.sampleRate
            Settings.channelCount = 2
            Settings.audioFormat = AVAudioFormat(
                standardFormatWithSampleRate: audioSession.sampleRate,
                channels: 2
            ) ?? AVAudioFormat()
            Settings.recordingBufferLength = .shortest
            Settings.fixTruncatedRecordings = true
            try AVAudioSession.sharedInstance().setCategory(
                .playAndRecord,
                mode: .default,
                options: [.defaultToSpeaker, .allowBluetoothA2DP, .mixWithOthers]
            )
            try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
            try (AVAudioSession.sharedInstance()).setActive(true)
        } catch {
            print("[Record] configureRecordingAndPlaybackOptions error")
        }
    }
    
	func checkHeadset() {
		let session = AVAudioSession.sharedInstance()

		var isWired = false
		var isBT = false

		// Kiểm tra đầu ra hiện tại
		for output in session.currentRoute.outputs {
			let type = output.portType

			if type == .headphones || type == .headsetMic {
				isWired = true
			}

			// Bluetooth A2DP, SCO, LE Audio
			if type == .bluetoothA2DP ||
				type == .bluetoothHFP ||
				type == .bluetoothLE {
				isBT = true
			}
		}

		self.hasHeadset = isWired || isBT
		self.isBluetoothHeadset = isBT

		print("🎧 Headset check → wired=\(isWired), bluetooth=\(isBT)")
	}

    func close() {
        #if !targetEnvironment(simulator)
        pitchTap?.stop()
        #endif
        if let engine {
            if engine.avEngine.isRunning {
                engine.stop()
            }
        }
        resetAmplitudeGate()
        #if !targetEnvironment(simulator)
        pitchTap = nil
        #endif
        micMixer = nil
        vocalMixer = nil
        silencer = nil
        mixer = nil
        engine = nil
    }
    
    public func setMicVolume(_ volume: Int) {
        if hasHeadset {
            if let silencer {
                silencer.volume = AUValue(Float(isBluetoothHeadset ? 0 : volume) / 100.0)
            }
            if let engine, engine.avEngine.isRunning {
                engine.input?.volume = AUValue(0.999)
            }
        } else {
            if let silencer {
                silencer.volume = 0
            }
            if let engine, engine.avEngine.isRunning {
                if volume == 0 {
                    engine.input?.volume = AUValue(0.001)
                } else {
                    engine.input?.volume = AUValue(Float(volume) / 100.0)
                }
            }
        }
    }
}
