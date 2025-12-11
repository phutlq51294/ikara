//
//  AudioKitRecorder+Controls.swift
//  IKara
//
//  Created by Codex on 22/02/2025.
//

import Foundation
import AudioKit
#if !targetEnvironment(simulator)
import SoundpipeAudioKit
#endif
import AVFAudio

extension AudioKitRecorder {
    
    func initBreath() {
        engine = AudioKit.AudioEngine()
        if let engine {
            if let input = engine.input {
                micMixer = Mixer(input)
                if let micMixer {
                    silencer = Mixer(micMixer)
                    if let silencer {
                        mixer = Mixer(silencer)
                        rawData = RawDataTap(
                            micMixer,
                            bufferSize: 1024,
                            callbackQueue: .global(),
                            handler: { [weak self] floatArray in
                                DispatchQueue.main.async { [weak self] in
                                    guard let self else { return }
                                    let numberOfSamples = floatArray.count
                                    var amp = Double(0)
                                    for index in 0..<numberOfSamples {
                                        amp = max(amp, Double(abs(floatArray[index] * 32_767.0)))
                                    }
                                    self.delegate?.onVolume(amp)
                                }
                            }
                        )
                        if !engine.avEngine.isRunning {
                            engine.output = mixer
                        }
                        
                        if !engine.avEngine.isRunning {
                            resumeEngine()
                        }
                        if !(engine.avEngine.isRunning) {
                            return
                        }
                        rawData?.start()
                        setMicVolume(100)
                    }
                }
            }
        }
    }
}
