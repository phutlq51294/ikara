//
//  DetectPitchManager.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 26/11/25.
//

import AudioKit
#if !targetEnvironment(simulator)
import SoundpipeAudioKit
#endif
import AVFAudio

protocol DetectPitchManagerDelegate: AnyObject {
    func detectPitchManagerDidUpdatePitch(
        _ pitch: Int,
        amp: Float
    )  // MIDI pitch 0-127, amplitude
    func detectPitchManagerDidFinishPlaying()
    func detectPitchManagerDidFailWithError(_ error: String)
    func detectPitchManagerDidRenderFrame(_ frame: Int64)
}

class DetectPitchManager {
    weak var delegate: DetectPitchManagerDelegate?
    
    private var engine: AudioEngine!
    var playerAudio: CustomRawPlayer!
    var vocalMixer: Mixer!
    var isPauseDetectPitch: Bool = false
    
    // Pitch range từ MIDI file
    private var minPitch: Int {
        midiInfo.minPitch
    }
    private var maxPitch: Int {
        midiInfo.maxPitch
    }
    
    // MIDI info
    private var midiInfo: MIDIInfo!
    
    // Queue riêng cho xử lý pitch
    private let pitchProcessingQueue = DispatchQueue(label: "com.ikara.pitchProcessing", qos: .userInitiated)
    
    private let karaokePath: URL
    
    init(karaokePath: URL) {
        self.karaokePath = karaokePath
        PermissionUtils.initPermision()
        initRecoder()
    }
   
    func setMIDIInfo(_ info: MIDIInfo) {
        midiInfo = info
    }
    
    func getCurrentTime() -> TimeInterval {
        return playerAudio?.currentTime ?? 0
    }
    
    var micMixer: Mixer!
#if !targetEnvironment(simulator)
    /// Pitch tap for detecting pitch from microphone input
    var pitchTap: PitchTap?
#endif

    private func initRecoder() {
        engine = AudioEngine()
        guard let input = engine.input else {
            return
        }
        playerAudio = CustomRawPlayer(fileURL: karaokePath)
        playerAudio.delegate = self
        
        micMixer = Mixer(input)
        vocalMixer = Mixer(micMixer)
        handleRawData(input: micMixer)
        engine.output = Mixer(vocalMixer, playerAudio)
        vocalMixer.volume = 0
        input.volume = 1
        playerAudio.volume = 1
        try? engine.start()
    }
    
    private func handleRawData(input: Node) {
#if !targetEnvironment(simulator)
        pitchTap = PitchTap(input, bufferSize: 512) { [weak self] frequency, amplitude in
            guard let self = self, !self.isPauseDetectPitch else { return }
            // Xử lý trên queue riêng
            self.pitchProcessingQueue.async { [weak self] in
                guard let self = self else { return }
                var rawPitch: Int = self.minPitch
                
                var amp: Float = 0.0
                
                // Kiểm tra có dữ liệu không
                if !frequency.isEmpty && !amplitude.isEmpty {
                    // Lấy phần tử đầu tiên (fundamental frequency)
                    let freq = frequency[0]
                    amp = amplitude[0]
                    // Chỉ xử lý khi có amplitude đủ mạnh (giảm noise)
                    let midiPitch = self.frequencyToMIDI(frequency: freq)
                    rawPitch = midiPitch
                }
                
                // Gọi delegate với cả pitch, amplitude, pitchFloat và freq
                self.delegate?.detectPitchManagerDidUpdatePitch(rawPitch, amp: amp)
            }
        }
#endif
    }
    
    private func frequencyToMIDI(frequency: Float) -> Int {
        guard frequency > 0 else { return 0 }
        let midi = 69 + 12 * log2f(frequency / 440.0)
        return Int(round(midi))
    }
    
    private func frequencyToMIDIFloat(frequency: Float) -> Float {
        guard frequency > 0 else { return 0 }
        let midi = 69 + 12 * log2f(frequency / 440.0)
        return midi
    }
    
    func record() {
        isPauseDetectPitch = false
#if !targetEnvironment(simulator)
        pitchTap?.start()
#endif
        playerAudio.play()
    }
    
    func pause() {
        isPauseDetectPitch = true
        playerAudio.pause()
    }
    
    func resume() {
        isPauseDetectPitch = false
        playerAudio.resume()
    }
    
    func stop() {
        isPauseDetectPitch = true
#if !targetEnvironment(simulator)
        pitchTap?.stop()
#endif
        playerAudio.stop()
    }
    
    func destroy() {
        stop()
        engine.stop()
    }
    
    func seek(to time: TimeInterval) {
        playerAudio.seek(to: time)
    }
    
    func getDuration() -> TimeInterval {
        return playerAudio?.duration ?? 0
    }
    
    deinit {
        // Cleanup audio engine và resources
        destroy()
        
        // Set delegate = nil để break bất kỳ reference nào còn lại
        delegate = nil
        
        // Set playerAudio delegate = nil
        playerAudio?.delegate = nil
        
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}

// MARK: - CustomRawPlayerDelegate
extension DetectPitchManager: CustomRawPlayerDelegate {
    func customRawPlayer(_ player: CustomRawPlayer, didFinishPlaying: Bool) {
        delegate?.detectPitchManagerDidFinishPlaying()
    }
    
    func customRawPlayer(_ player: CustomRawPlayer, didRenderFrame frame: Int64) {
        delegate?.detectPitchManagerDidRenderFrame(frame)
    }
    
    func customRawPlayer(_ player: CustomRawPlayer, didFailWithError error: String) {
        delegate?.detectPitchManagerDidFailWithError(error)
    }
    
    func customRawPlayer(_ player: CustomRawPlayer, didRenderBuffer buffer: AVAudioPCMBuffer, withFrame frame: Int64) {
        // Handle buffer rendered if needed
    }
}
