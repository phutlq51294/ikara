//
//  AudioKitRecorder+Controls.swift
//  IKara
//
//  Created by Codex on 22/02/2025.
//

import Foundation
import AudioKit
#if !targetEnvironment(simulator)
import AudioKitEX
#endif
import AVFAudio

extension AudioKitRecorder {
    func initRhythm() {
        rhythmQueue.async { [weak self] in
            guard let self = self else { return }
            self.engine = AudioKit.AudioEngine()
            if let engine = self.engine {
                self.appleSampler = AppleSampler()
                
                // Load SoundFont percussion bank (bank 128) - Standard Drum Kit
                do {
                    try self.appleSampler?.loadSoundFont(
                        "Arachno_SoundFont_Only_DrumKit",
                        preset: 0,
                        bank: 128,
                        in: .main
                    )
                } catch {
                    print("[AudioKitRecorder] Lỗi khi load SoundFont: \(error)")
                }
                
                if let sampler = self.appleSampler {
                    engine.output = sampler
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
    
    func playBeat() {
        rhythmQueue.async { [weak self] in
            guard let self = self else { return }
            // Dừng note rest nếu đang phát (Low Woodblock)
            self.appleSampler?.stop(noteNumber: 77, channel: 9)
            // Phát High Woodblock (MIDI 76) với velocity 110 để tạo tiếng tick
            self.appleSampler?.play(noteNumber: 76, velocity: 110, channel: 9)
        }
    }
    
    func playRest() {
        rhythmQueue.async { [weak self] in
            guard let self = self else { return }
            // Dừng note beat nếu đang phát (High Woodblock)
            self.appleSampler?.stop(noteNumber: 76, channel: 9)
            // Phát Low Woodblock (MIDI 77) với velocity 90 để tạo tiếng tick nhẹ hơn
            self.appleSampler?.play(noteNumber: 77, velocity: 90, channel: 9)
        }
    }
}
