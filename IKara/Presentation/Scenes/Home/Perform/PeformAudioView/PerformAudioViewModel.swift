//
//  PerformAudioViewModel.swift
//  IKara
//
//  Created by admin on 18/11/25.
//

import Combine
import SwiftUI
import UIKit

class PerformAudioViewModel: ObservableObject {
    let lesson: Performance
    let midiPath: URL
    let karaokePath: URL
    
    @Published var appFetchState: AppFetchState = .idle
    
    @Published var notes: [Note] = []
    @Published var currentTime: TimeInterval = 0
    @Published var currentPitch: Int = 0
    @Published var isPlaying: Bool = true
    @Published var isLoading: Bool = false
    @Published var isShowOverlayView: Bool = false
    @Published var lyricsGroups: [LyricsGroupInfo] = [] // Danh sách các nhóm lyrics đã được xử lý
    @Published var dialogType: PerformDialog = .hidden
    @Published var score: Int?
    let pixelsPerSecond: CGFloat = 200
    
    // MARK: - Private Properties
    private var midi: MidiManager?
    private var audioManager: DetectPitchManager?
    
    private var audioDuration: TimeInterval = 0
    private var hasStartedPlaying: Bool = false
    
    private var displayLink: CADisplayLink?

    // MARK: - Hit Info
    @Published var hitInfos: [UUID: HitInfo] = [:]

    // MARK: - Pitch Range
    var pitchRange: (min: Int, max: Int) = (40, 80)
    
    // MARK: - Tolerance
    var pitchTolerance: Int = 3
    var timeTolerance: TimeInterval = 0
    
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init
    init(lesson: Performance, midiPath: URL, karaokePath: URL) {
        self.lesson = lesson
        self.midiPath = midiPath
        self.karaokePath = karaokePath
    }
    
    var description: String {
        switch score ?? 0 {
        case 75...100: return Localization.practiceResult3.localizedString
        case 50..<75: return Localization.practiceResult2.localizedString
        case 25..<50: return Localization.practiceResult1.localizedString
        default: return Localization.practiceResult0.localizedString
        }
    }
    
    func initialize() {
        initAudio()
        loadMIDIFile(url: midiPath)
    }
    
    func initAudio() {
        guard appFetchState == .idle else { return }
        
        midi = MidiManager()
        audioManager = DetectPitchManager(karaokePath: karaokePath)
        
        midi?.delegate = self
        audioManager?.delegate = self
    }
    
    // MARK: - DisplayLink Setup
    private func setupDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(displayLinkTick(_:)))
        displayLink?.add(to: .main, forMode: .common)
        displayLink?.isPaused = true
    }
    
    // MARK: - 🔥 SUPER SMOOTH TIMELINE (EXPONENTIAL INTERPOLATION)
    @objc
    private func displayLinkTick(_ link: CADisplayLink) {
        guard isPlaying, let audioManager = audioManager else { return }
        // thời gian thật (audio time tính bằng frame/sampleRate)
        let targetTime = audioManager.getCurrentTime()

        // chênh lệch giữa UI và audio
        let diff = targetTime - currentTime

        // nếu lệch nhỏ → nội suy
        if abs(diff) > 0.0005 {
            currentTime += diff * 0.25   // độ mượt chính
        } else {
            currentTime = targetTime
        }
    }
    
    // MARK: - Playback Controls
    func onRecord() {
        isPlaying.toggle()
    }
    
    func onRestart() {
        // Pause displayLink trước khi restart
        displayLink?.isPaused = true
        dialogType = .hidden
        // Stop và reset audio
        audioManager?.stop()
        audioManager?.seek(to: 0)
        
        // Reset tất cả state
        currentTime = 0
        let lyricsGroups = self.lyricsGroups
        self.lyricsGroups = []
        currentPitch = 0
        hasStartedPlaying = false
        isPlaying = false
        isShowOverlayView = false
        
        // Clear hit info
        hitInfos.removeAll()
        
        // Play lại từ đầu
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.lyricsGroups = lyricsGroups
            self.play()
        }
    }
    
    func onExit() {
        // 1. Invalidate và cleanup displayLink trước (giải phóng strong reference)
        displayLink?.invalidate()
        displayLink = nil
        
        // 2. Cleanup audio manager
        audioManager?.destroy()
        
        // 3. Set delegate = nil để break retain cycle (mặc dù delegate là weak, nhưng set nil để chắc chắn)
        midi?.delegate = nil
        audioManager?.delegate = nil
        
        // 4. Cancel tất cả Combine subscriptions
        cancellables.removeAll()
    }
    
    // MARK: - Load MIDI
    func loadMIDIFile(url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("Không tìm thấy file MIDI: \(url.path)")
            return
        }
        isLoading = true
        hasStartedPlaying = false
        currentTime = 0
        
        hitInfos.removeAll()
        
        midi?.parse(url: url)
    }
    
    // MARK: - Play / Pause
    func play() {
        isPlaying = true
        isShowOverlayView = false
        
        if hasStartedPlaying {
            audioManager?.resume()
        } else {
            hasStartedPlaying = true
            currentTime = 0
            hitInfos.removeAll()
            audioManager?.record()
        }
        
        displayLink?.isPaused = false
    }
    
    func pause() {
        isShowOverlayView = true
        isPlaying = false
        
        displayLink?.isPaused = true
        audioManager?.pause()
        audioManager?.seek(to: currentTime)
    }
    
    // MARK: - Playback end
    func updatePlayback() {
        guard isPlaying else { return }
        if currentTime >= totalDuration {
            pause()
        }
    }
    
    // MARK: - Score Calculation
    func calculateAndPrintScore() {
        guard !notes.isEmpty else {
            return
        }
        
        var totalCoverage: Double = 0
        var noteCount = 0
        var perfectNotes = 0
        var missedNotes = 0
        
        for note in notes {
            let noteDuration = note.duration
            guard noteDuration > 0 else { continue }
            
            var hitDuration: TimeInterval = 0
            
            if let hitInfo = hitInfos[note.id] {
                // Tính tổng thời gian đã hát đúng trong note
                for position in hitInfo.positions {
                    let start = max(position.start, note.startTime)
                    let end = min(position.end, note.startTime + noteDuration)
                    if end > start {
                        hitDuration += end - start
                    }
                }
            }
            
            // Tính tỷ lệ coverage cho note này (0-1)
            let coverage = min(1.0, hitDuration / noteDuration)
            totalCoverage += coverage
            noteCount += 1
            
            if coverage >= 0.5 {
                perfectNotes += 1
            } else if coverage < 0.3 {
                missedNotes += 1
            }
        }
        
        // Tính điểm trung bình (0-100)
        let averageCoverage = noteCount > 0 ? totalCoverage / Double(noteCount) : 0
        let score = Int(averageCoverage * 100)
        self.score = score
    }
    
    var totalDuration: TimeInterval {
        let midiDuration = notes.last.map { $0.startTime + $0.duration } ?? 0
        return max(midiDuration, audioDuration)
    }
    
    // MARK: - Note Matching
    func findMatchingNote(pitch: Int, at time: TimeInterval, amp: Float) -> [Note] {
        notes.filter {
            let startTime = $0.startTime
            let endTime = $0.startTime + $0.duration
            let inTime = time >= startTime - timeTolerance && time <= endTime + timeTolerance
            let samePitch = abs(
                PitchValueOfNote
                    .pitchNote(from: pitch).rawValue - $0.pitchNote.rawValue
            ) <= pitchTolerance
            return inTime && samePitch && amp > 0.2
        }
    }
    
    func findMatchingNoteAtTime(at time: TimeInterval) -> [Note] {
        notes.filter { time >= $0.startTime && time <= $0.startTime + $0.duration }
    }
    
    func cacucaltePitchRange(notes: [Note]) -> (min: Int, max: Int) {
        guard !notes.isEmpty else { return (40, 80) }
        let pitches = notes.map { $0.pitch }
        let minPitch = pitches.min() ?? 40
        let maxPitch = pitches.max() ?? 80
        let padding = max(2, (maxPitch - minPitch) / 10)
        return (minPitch - padding, maxPitch + padding)
    }
    
    deinit {
        // Cleanup trong deinit (backup, nhưng onExit() nên được gọi trước)
        displayLink?.invalidate()
        displayLink = nil
        midi?.delegate = nil
        audioManager?.delegate = nil
        cancellables.removeAll()
        Logger.debug(message: "\(Self.self) deinit")
    }
}

// MARK: - MIDI Delegate
extension PerformAudioViewModel: MidiDelegate {
    func midiDidParseNotes(
        _ notes: [Note],
        minPitch: Int,
        maxPitch: Int,
        tempo: Double,
        lyricsGroups: [LyricsGroupInfo]
    ) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self, let audioManager else { return }
            self.pitchRange = self.cacucaltePitchRange(notes: notes)
            self.notes = notes
            self.lyricsGroups = lyricsGroups
            self.isLoading = false
            setupDisplayLink()
            let info = MIDIInfo(tempo: tempo, notes: notes, minPitch: minPitch, maxPitch: maxPitch)
            audioManager.setMIDIInfo(info)
            self.audioDuration = audioManager.getDuration()
            self.play()
        }
    }
    
    func midiDidFailWithError(_ error: Error) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.isLoading = false
            print("MIDI parsing error:", error)
        }
    }
}

// MARK: - AudioKitManagerDelegate
extension PerformAudioViewModel: DetectPitchManagerDelegate {
    
    func detectPitchManagerDidRenderFrame(_ frame: Int64) {
        // không dùng nữa (displayLinkTick xử lý currentTime)
    }
    
    func detectPitchManagerDidUpdatePitch(_ pitch: Int, amp: Float) {
        guard isPlaying else { return }
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let time = self.currentTime
            
            let matches = self.findMatchingNote(pitch: pitch, at: time, amp: amp)
            
            if let last = matches.last {
                self.currentPitch = last.pitch
            } else if amp > 0.2 && pitch > self.pitchRange.min && pitch < self.pitchRange.max {
                self.currentPitch = pitch
            }
            
            var newHit = self.hitInfos
            
            for note in matches {
                let start = note.startTime
                let end = start + note.duration
                
                let newRange: Position
                
                if note.duration < 0.2 {
                    newRange = Position(start: start, end: end)
                } else {
                    newRange = Position(
                        start: max(start, time - 0.1),
                        end: min(end, time + 0.05)
                    )
                }
                
                if var exist = newHit[note.id] {
                    if let lastIndex = exist.positions.indices.last,
                       let last = exist.positions.last,
                       last.end >= newRange.start - 0.01 {
                        exist.positions[lastIndex].end = max(last.end, newRange.end)
                    } else {
                        if exist.positions.count < 100 {
                            exist.positions.append(newRange)
                        }
                    }
                    newHit[note.id] = exist
                } else {
                    newHit[note.id] = HitInfo(positions: [newRange])
                }
            }
            
            self.hitInfos = newHit
        }
    }
    
    func detectPitchManagerDidFinishPlaying() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.pause()
            self.calculateAndPrintScore()
        }
    }
    
    func detectPitchManagerDidFailWithError(_ error: String) {
        print("AudioKitManager error:", error)
    }
}
