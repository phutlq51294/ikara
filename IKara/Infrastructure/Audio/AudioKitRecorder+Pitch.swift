//
//  AudioKitRecorder+Pitch.swift
//  iKara
//
//  Updated: 2025-11-25
//
//
//  AudioKitRecorder+Pitch.swift
//  iKara
//
//  Updated & Optimized: 2025-11-26
//

import Foundation
import AudioKit
#if !targetEnvironment(simulator)
import SoundpipeAudioKit
#endif
import AVFAudio

public protocol AudioKitRecorderPracticeDelegate: AnyObject {
    func onMidi(_ midi: Int)
    func onTutorialFinish()
}

extension AudioKitRecorder: CustomRawPlayerDelegate {
    public func customRawPlayer(_ player: AudioKit.CustomRawPlayer, didFinishPlaying: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegatePractice?.onTutorialFinish()
        }
    }
    
    public func customRawPlayer(_ player: AudioKit.CustomRawPlayer, didRenderFrame frame: Int64) {
    }
    
    public func customRawPlayer(_ player: AudioKit.CustomRawPlayer, didFailWithError error: String) {
    }
    
    public func customRawPlayer(
        _ player: AudioKit.CustomRawPlayer,
        didRenderBuffer buffer: AVAudioPCMBuffer,
        withFrame frame: Int64
    ) {
        // didRenderBuffer có buffer với format chính xác, có thể dùng để lấy sample rate
        // Nhưng didRenderFrame đã đủ để update time, nên không cần xử lý ở đây
    }
    
    func initTutorital(mp3Url: String?) {
        praticeQueue.async { [weak self] in
            guard let self = self else { return }
            self.engine = AudioKit.AudioEngine()
            if let engine {
                // Lấy mp3 từ bundle
                var playAudioUrl: URL?
                if let mp3Url = mp3Url, !mp3Url.isEmpty {
                    let mp3Name = mp3Url.replacingOccurrences(of: ".mp3", with: "")
                    playAudioUrl = Bundle.main.url(forResource: mp3Name, withExtension: "mp3")
                }
                
                if let url = playAudioUrl {
                    self.playAudio = CustomRawPlayer(fileURL: url)
                    self.playAudio?.delegate = self
                    self.playAudio?.volume = 1 // Quan trọng: set volume để phát được qua loa ngoài
                    
                    if let playAudio = self.playAudio {
                        self.mixer = Mixer(playAudio)
                    }
                    
                    if let mixer = self.mixer {
                        if !engine.avEngine.isRunning {
                            engine.output = mixer
                        }
                        
                        if !engine.avEngine.isRunning {
                            self.resumeEngine()
                        }
                        if !(engine.avEngine.isRunning) {
                            return
                        }
                    }
                }
            }
        }
    }
    
    func playTutorial() {
        praticeQueue.async { [weak self] in
            guard let self = self else { return }
            self.playAudio?.play()
        }
    }
    
    func getMp3TutorialDuration() -> TimeInterval {
        return playAudio?.duration ?? 0
    }
    
    func getMp3PracticePosition() -> TimeInterval {
        return playAudio?.currentTime ?? 0
    }
    
    func pauseTutorital() {
        praticeQueue.async { [weak self] in
            guard let self = self else { return }
            playAudio?.pause()
        }
    }
    
    func resumeTutorital() {
        praticeQueue.async { [weak self] in
            guard let self = self else { return }
            playAudio?.resume()
        }
    }
    
    func closeTutorial() {
        playAudio = nil
        close()
    }
	
	private func processPitchTapForOctave4(pitches: [Float], amplitudes: [Float]) {
		
		guard let observation = dominantObservation(pitches: pitches, amplitudes: amplitudes) else {
			print("🎵 PitchTap: No dominant observation")
			return
		}
        
		updateMaxVolume(with: observation.amplitude)
		
		let frequency = observation.frequency
		guard let midiValue = quantizedMidi(from: frequency) else {
			print("🎵 PitchTap: quantizedMidi FAILED - frequency: \(String(format: "%.2f", frequency))Hz")
			return
		}
		
		// 🔹 Gate: Kiểm tra anomaly (frequency quá cao/thấp, jump quá lớn)
		if logAnomalyIfNeeded(frequency: frequency, midi: midiValue) {
			print("🎵 PitchTap: Anomaly detected - frequency: \(String(format: "%.2f", frequency))Hz, midi: \(midiValue), lastStable: \(lastStableMidi ?? -1)")
			return
		}
		
        let stabilizedMidiValue = midiValue
		
		// 🔹 Gate: Tránh octave 1 và 2, chỉ cho phép từ octave 3 trở lên (MIDI >= 36)
		// Vì giọng nam trầm thường từ octave 3 trở lên
		if stabilizedMidiValue < 36 {
			print("🎵 PitchTap: Octave filter FAILED - stabilizedMidi: \(stabilizedMidiValue) < 36 (octave 0-2)")
			return
		}
		
		// 🔹 Kiểm tra MIDI range tuyệt đối với tolerance ±12 semitones (cho phép giọng nam trầm)
		// Để đảm bảo MIDI được accept nằm trong phạm vi hợp lý để cursor có thể vẽ đúng
		if let rangeAbsolute = midiRangeAbsolute {
			let validMinMIDI = rangeAbsolute.min - 9  // Cho phép giọng nam trầm hát thấp hơn range
			let validMaxMIDI = rangeAbsolute.max + 9  // Cho phép giọng cao hát cao hơn range
			if stabilizedMidiValue < validMinMIDI || stabilizedMidiValue > validMaxMIDI {
				print("🎵 PitchTap: MIDI rangeAbsolute FAILED - stabilizedMidi: \(stabilizedMidiValue), validRange: \(validMinMIDI)-\(validMaxMIDI), absoluteRange: \(rangeAbsolute.min)-\(rangeAbsolute.max)")
				return
			}
		}
		
		// 🔹 Kiểm tra nếu MIDI nhảy quá xa so với MIDI hiện tại (tránh cursor nhảy lộn xộn)
		// Cho phép nhảy tối đa 6 semitones (nửa octave) trong một lần
		if let lastStable = lastStableMidi {
			let jump = abs(stabilizedMidiValue - lastStable)
			if jump > 6 {
				print("🎵 PitchTap: MIDI jump too large - stabilizedMidi: \(stabilizedMidiValue), lastStable: \(lastStable), jump: \(jump) semitones (max: 6)")
				return
			}
		}
		
		lastAcceptedAmplitude = observation.amplitude
		
		DispatchQueue.main.async { [weak self] in
			guard let self else { return }
			self.delegatePractice?.onMidi(stabilizedMidiValue)
		}
	}
    
    func initPratice(mp3Url: String?, midiRange: (min: Int, max: Int)? = nil, midiRangeAbsolute: (min: Int, max: Int)? = nil) {
        self.midiRange = midiRange
        self.midiRangeAbsolute = midiRangeAbsolute
        engine = AudioKit.AudioEngine()
        if let engine {
            if let input = engine.input {
                micMixer = Mixer(input)
                if let micMixer {
                    silencer = Mixer(micMixer)
                    if let silencer {
                        #if !targetEnvironment(simulator)
                        pitchTap = PitchTap(input, bufferSize: 4096) { [weak self] pitches, amps in
                            self?.processPitchTapForOctave4(pitches: pitches, amplitudes: amps)
                        }
                        #endif
                        var playAudioUrl: URL?
                        if let mp3Url = mp3Url, !mp3Url.isEmpty {
                            let mp3Name = mp3Url.replacingOccurrences(of: ".mp3", with: "")
                            playAudioUrl = Bundle.main.url(forResource: mp3Name, withExtension: "mp3")
                        }
                        
                        if let url = playAudioUrl {
                            self.playAudio = CustomRawPlayer(fileURL: url)
                            self.playAudio?.delegate = self
                            self.playAudio?.volume = 1
                            
                            mixer = Mixer(silencer, playAudio!)
                            
                            if !engine.avEngine.isRunning {
                                engine.output = mixer
                            }
                            
                            if !engine.avEngine.isRunning {
                                resumeEngine()
                            }
                            if !(engine.avEngine.isRunning) {
                                return
                            }
                            silencer.volume = 0
                            engine.input?.volume = AUValue(1)
                        }
                    }
                }
            }
        }
    }
    
    func startPratice() {
        print("🎵 startPratice: Starting PitchTap and audio")
        #if !targetEnvironment(simulator)
        if let pitchTap = pitchTap {
            pitchTap.start()
            print("🎵 startPratice: PitchTap started")
        } else {
            print("🎵 startPratice: ⚠️ PitchTap is nil!")
        }
        #else
        print("🎵 startPratice: Simulator - PitchTap disabled")
        #endif
        
        if let playAudio = playAudio {
            playAudio.play()
            print("🎵 startPratice: Audio playing")
        } else {
            print("🎵 startPratice: ⚠️ playAudio is nil!")
        }
    }
    
    func resumePratice() {
        #if !targetEnvironment(simulator)
        pitchTap?.start()
        #endif
        playAudio?.resume()
    }
    
    func pausePratice() {
        #if !targetEnvironment(simulator)
        pitchTap?.stop()
        #endif
        playAudio?.pause()
    }
    
    func stopPratice() {
        #if !targetEnvironment(simulator)
        pitchTap?.stop()
        #endif
        playAudio?.stop()
    }
    
    func onRetry() {
        playAudio?.seek(to: 0)
    }
}
