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
    struct PitchObservation {
        let frequency: Double
        let amplitude: Double
    }

    func processPitchTap(pitches: [Float], amplitudes: [Float]) {
        guard let observation = dominantObservation(pitches: pitches, amplitudes: amplitudes) else {
            return
        }

        updateMaxVolume(with: observation.amplitude)

        guard amplitudePassesGate(observation.amplitude) else {
            return
        }

        let frequency = observation.frequency
        guard let midiValue = quantizedMidi(from: frequency) else {
            return
        }
        if logAnomalyIfNeeded(frequency: frequency, midi: midiValue) {
            return
        }
        guard let stabilizedMidi = stabilizedMidi(for: midiValue) else {
            return
        }

        lastAcceptedAmplitude = observation.amplitude

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.delegate?.onMidi(stabilizedMidi)
        }
    }

    func dominantObservation(pitches: [Float], amplitudes: [Float]) -> PitchObservation? {
        let sampleCount = min(pitches.count, amplitudes.count)
        guard sampleCount > 0 else { return nil }

        var bestIndex = 0
        var bestAmplitude = amplitudes[0]
        for index in 1..<sampleCount where amplitudes[index] > bestAmplitude {
            bestAmplitude = amplitudes[index]
            bestIndex = index
        }

        let amplitude = Double(bestAmplitude)
        guard amplitude.isFinite, amplitude >= minimumAmplitude else {
            return nil
        }

        let frequency = Double(pitches[bestIndex])
        guard frequency.isFinite, frequency > 0 else {
            return nil
        }

        return PitchObservation(frequency: frequency, amplitude: amplitude)
    }

    func quantizedMidi(from frequency: Double) -> Int? {
        guard frequency > 0 else { return nil }
        let midiValue = Int(round(hzToMidi(frequency)))
        return midiValue
    }

    func updateMaxVolume(with amplitude: Double) {
        guard amplitude.isFinite else { return }
        let clamped = max(0, min(1, amplitude))
        let percentage = Int((clamped * 100).rounded())
        if percentage > (maxCurrentVolume ?? 0) {
            maxCurrentVolume = percentage
        }
    }

    func amplitudePassesGate(_ amplitude: Double) -> Bool {
        guard amplitude.isFinite else { return false }
        if amplitude < amplitudeGateThreshold {
            resetAmplitudeGate()
            return false
        }

        if isAmplitudeGateUnlocked {
            return true
        }

        let now = CFAbsoluteTimeGetCurrent()
        if let start = amplitudeGateStart {
            if now - start >= amplitudeSustainDuration {
                isAmplitudeGateUnlocked = true
                return true
            }
        } else {
            amplitudeGateStart = now
        }

        return false
    }

    func resetAmplitudeGate() {
        amplitudeGateStart = nil
        isAmplitudeGateUnlocked = false
        resetPitchTracking()
    }

    func hzToMidi(_ hz: Double) -> Double { 69.0 + 12.0 * log2(hz / 440.0) }

    func midiToNote(_ midiValue: Double) -> String {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let roundedMidiValue = Int(round(midiValue))
        let noteName = names[(roundedMidiValue % 12 + 12) % 12]
        let oct = roundedMidiValue / 12 - 1
        return "\(noteName)\(oct)"
    }

    func createNodeRecorder(node: Node) -> NodeRecorder? {
        do {
            return try NodeRecorder(node: node)
        } catch {
            return nil
        }
    }
    
    func initVoiceRange() {
        engine = AudioKit.AudioEngine()
        if let engine {
            if let input = engine.input {
                micMixer = Mixer(input)
                if let micMixer {
                    silencer = Mixer(micMixer)
                    if let silencer {
                        #if !targetEnvironment(simulator)
                        pitchTap = PitchTap(input, bufferSize: 4096) { [weak self] pitches, amps in
                            self?.processPitchTap(pitches: pitches, amplitudes: amps)
                        }
                        #endif
                        mixer = Mixer(silencer)
                        
                        if !engine.avEngine.isRunning {
                            engine.output = mixer
                        }
                        
                        if !engine.avEngine.isRunning {
                            resumeEngine()
                        }
                        if !(engine.avEngine.isRunning) {
                            return
                        }
                        resetAmplitudeGate()
                        resetPitchTracking()
                        #if !targetEnvironment(simulator)
                        pitchTap?.start()
                        #endif
                        setMicVolume(100)
                    }
                }
            }
        }
    }

    func pauseEngine() {
        DispatchQueue.global().async { [weak self] in
            guard let self else { return }
            if let engine {
                engine.pause()
            }
        }
    }

    func resumeEngine() {
        initPermision()
        do {
            if let engine {
                engine.stop()
                try engine.start()
                print("checkengine startttt")
            }
        } catch {
			print("resumeEngine \(error)")
        }
    }

    func stabilizedMidi(for midi: Int) -> Int? {
        let now = CFAbsoluteTimeGetCurrent()

        if let stable = lastStableMidi,
            abs(stable - midi) <= midiStabilityTolerance {
            midiCandidate = nil
            return stable
        }

        if var candidate = midiCandidate {
            if abs(candidate.value - midi) <= midiStabilityTolerance {
                candidate.value = midi
                midiCandidate = candidate
            } else {
                midiCandidate = (value: midi, start: now)
            }
        } else {
            midiCandidate = (value: midi, start: now)
        }

        if let candidate = midiCandidate,
            now - candidate.start >= midiHoldDuration {
            lastStableMidi = candidate.value
            midiCandidate = nil
            return candidate.value
        }

        return lastStableMidi
    }

    func resetPitchTracking() {
        lastStableMidi = nil
        midiCandidate = nil
    }

    @discardableResult
    func logAnomalyIfNeeded(frequency: Double, midi: Int) -> Bool {
        var reasons: [String] = []
        var shouldRegate = false
        var shouldResetPitch = false // Chỉ reset pitch tracking khi có jump lớn
        
        // Kiểm tra frequency quá cao - chỉ reset gate, không reset pitch tracking
        if frequency >= anomalyFrequencyThreshold {
            reasons.append("freq>=\(Int(anomalyFrequencyThreshold))Hz")
            shouldRegate = true // Reset gate khi có note quá cao
            // Không reset pitch tracking vì có thể là noise từ môi trường
        }
        
        if frequency <= minimumAcceptedFrequency {
            reasons.append("freq<=\(Int(minimumAcceptedFrequency))Hz")
            shouldRegate = true
            // Không reset pitch tracking vì có thể là noise từ môi trường
        }
        
        // Chỉ reset pitch tracking khi có jump lớn từ lastStableMidi
        if let stable = lastStableMidi {
            let downwardJump = stable - midi
            if downwardJump >= anomalyJumpSemitones {
                reasons.append("down=\(downwardJump)st from \(stable)")
                shouldRegate = true
                shouldResetPitch = true // Reset pitch tracking khi có jump lớn
            }
            
            // Kiểm tra upward jump quá lớn (note quá cao so với stable)
            let upwardJump = midi - stable
            if upwardJump >= anomalyJumpSemitones {
                reasons.append("up=\(upwardJump)st from \(stable)")
                shouldRegate = true
                shouldResetPitch = true // Reset pitch tracking khi có jump lớn
            }
        }
        
        guard !reasons.isEmpty else { return false }
        if shouldRegate {
            resetAmplitudeGate()
        }
        // Chỉ reset pitch tracking khi có jump lớn, không reset khi chỉ có frequency anomaly
        if shouldResetPitch {
            resetPitchTracking()
        }
        return shouldRegate
    }
}
