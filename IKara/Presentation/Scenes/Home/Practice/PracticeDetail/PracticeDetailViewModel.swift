//
//  PracticeDetailViewModel.swift
//  IKara
//
//  Created by Admin on 25/11/2025.
//
import SwiftUI
import AudioKit
import Combine
import AVFoundation

class PracticeDetailViewModel: ObservableObject {

	// MARK: - INPUT
	@Published var practice: Practice
    var practiceParts: [Practice]

	// MARK: - MIDI DATA
	@Published var midiNotes: [PracticeNoteData] = []
	var midiRange: (min: Int, max: Int)? // 🔹 MIDI range từ notes (quy về %12)
	var midiRangeAbsolute: (min: Int, max: Int)? // 🔹 MIDI range tuyệt đối (không quy về %12) - dùng cho visualization

	// MARK: - AUDIO STATE
	@Published var isPlayingTutorital: Bool = false
    @Published var isPracticePlaying = false
    
	@Published var currentTimeTutorial: Double = 0
	@Published var score: Int = 0
    @Published var showResult = false

	// MARK: - CURSOR
	var cursorMidi: Double = 0 // Khởi tạo với 0 (C) thay vì 60

	private let noteHeight: CGFloat = 34
	
	// MARK: - DURATION
	private var midiDuration: Double = 0      // tổng thời gian MIDI (MIDI-space)
	private var audioDuration: Double = 0     // tổng thời gian audio (MP3-space)
    var totalTicks: Double = 0

	// MARK: - AUDIOKIT
    private var recorder: AudioKitRecorder?
    
    // MARK: - TIMER
    private var tutorialTimer: Timer?

	// MARK: - FIREBASE SCORE
	@Injected var practiceUsecase: PracticeUsecase
	let user = UserManager.shared.getCurrentUser()
    var isStartPlayer = false
    
    // MARK: - CALLBACKS
    var onBack: (() -> Void)?

	// MARK: - INIT
    init(practice: Practice, practiceParts: [Practice]) {
		self.practice = practice
        self.practiceParts = practiceParts

        recorder = AudioKitRecorder()
		recorder?.delegatePractice = self
        recorder?.initTutorital(mp3Url: practice.mp3Url)

		loadMIDIFromBundle()
	}

    func startMp3Tutorial() {
        // 🔹 Reset currentTime về 0 khi bắt đầu phát
        currentTimeTutorial = 0
        recorder?.playTutorial()
        startTutorialTimer()
    }

    func getMp3TutorialDuration() -> TimeInterval {
        return recorder?.getMp3TutorialDuration() ?? 0
    }
    
    func getRecorderPosition() -> TimeInterval {
        return recorder?.getMp3PracticePosition() ?? 0
    }
    
    /// Lấy duration thực tế từ file MP3 bằng AVAudioFile
    /// 🔹 Tính theo Settings.sampleRate (48000) thay vì file sampleRate (44100) để khớp với AudioKit
    private func getActualAudioDuration() -> TimeInterval {
        let mp3Name = practice.mp3Url.replacingOccurrences(of: ".mp3", with: "")
        guard let url = Bundle.main.url(forResource: mp3Name, withExtension: "mp3") else {
            print("⚠️ MP3 file not found: \(mp3Name).mp3, using fallback duration")
            return 0  // Trả về 0 để dùng fallback
        }
        
        do {
            let audioFile = try AVAudioFile(forReading: url)
            let fileSampleRate = audioFile.fileFormat.sampleRate
            let duration = Double(audioFile.length) / fileSampleRate
            print("🎵 Actual audio duration: \(String(format: "%.3f", duration))s (length=\(audioFile.length), fileSampleRate=\(fileSampleRate), playbackSampleRate=\(fileSampleRate))")
            return duration
        } catch {
            print("⚠️ Failed to read audio file: \(error), using fallback duration")
            return 0  // Trả về 0 để dùng fallback
        }
    }
    
    func onCloseTutorial() {
        stopTutorialTimer()
        recorder?.closeTutorial()
    }
    
    func onPlayPauseTutorital() {
        if isPlayingTutorital {
            recorder?.resumeTutorital()
            startTutorialTimer()
        } else {
            recorder?.pauseTutorital()
            stopTutorialTimer()
        }
    }
    
    func seekTutorial(to time: Double) {
        recorder?.playAudio?.seek(to: time)
        currentTimeTutorial = time
    }
    
    func interrupt() {
        onBack?()
    }
    
    private func startTutorialTimer() {
        stopTutorialTimer()
        tutorialTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.isPlayingTutorital {
                self.currentTimeTutorial = self.getRecorderPosition()
            }
        }
    }
    
    private func stopTutorialTimer() {
        tutorialTimer?.invalidate()
        tutorialTimer = nil
    }
    
    func initPratice() {
        recorder?.initPratice(mp3Url: practice.mp3Url, midiRange: midiRange, midiRangeAbsolute: midiRangeAbsolute)
    }
    
    func startPratice() {
        if !isStartPlayer {
            isStartPlayer = true
            recorder?.startPratice()
        } else {
            recorder?.resumePratice()
        }
    }
    
    func onContinues() {
    }
    
    func onRetry() {
		cursorMidi = 0
        recorder?.onRetry()
    }
    
    func pausePratice() {
        recorder?.pausePratice()
    }
    
    func stopPratice() {
		cursorMidi = 0
        recorder?.stopPratice()
    }

	func loadMIDIFromBundle() {
		let name = practice.midiUrl.replacingOccurrences(of: ".mid", with: "")
		guard let url = Bundle.main.url(forResource: name, withExtension: "mid") else {
			print("❌ MIDI file not found: \(name).mid")
			return
		}

		let file = MIDIFile(url: url)
		
		// ✅ BƯỚC 1: Đọc PPQ và BPM từ MIDI
		guard let ppq = file.ticksPerBeat else {
			print("❌ Cannot read PPQ from MIDI file")
			return
		}
		
		var bpm: Double = 120.0
		if let tempoTrack = file.tempoTrack {
			bpm = Double(tempoTrack.tempo)
		}
		
		print("📊 MIDI Info:")
		print("   → PPQ: \(ppq)")
		print("   → BPM: \(String(format: "%.2f", bpm))")
		
		// Parse ra các note từ ticks (tính đúng chuẩn MIDI)
		let rawResult = parseMIDITracksFromTicks(file: file, ppq: Double(ppq), bpm: bpm)
		var sortedResult = rawResult
		sortedResult.sort { $0.startTime < $1.startTime }
		
		// Tính tổng thời gian của MIDI từ notes (chính xác hơn - chỉ tính phần có notes)
		let firstStart = sortedResult.map { $0.startTime }.min() ?? 0
		let lastEnd = sortedResult.map { $0.startTime + $0.duration }.max() ?? 0
		midiDuration = max(0, lastEnd - firstStart)
		// Lấy tổng thời gian audio MP3 (chỉ để log, không dùng để scale)
		audioDuration = getActualAudioDuration()
		
		midiNotes = sortedResult.map { note in
			PracticeNoteData(
				midi: note.midi,
				startTime: note.startTime,  // Giữ nguyên startTime từ ticks
				duration: note.duration,
				realDuration: note.duration, // Dùng duration cho cả realDuration
				velocity: note.velocity
			)
		}
		
		// 🔹 Tính MIDI range từ notes
		if !midiNotes.isEmpty {
			// Range quy về %12 (dùng cho processPitchTapForOctave4)
			let noteInOctaves = midiNotes.map { $0.midi % 12 }
			let minNote = noteInOctaves.min() ?? 0
			let maxNote = noteInOctaves.max() ?? 0
			midiRange = (min: minNote, max: maxNote)
			
			// Range tuyệt đối (dùng cho visualization)
			let minMidi = midiNotes.map { $0.midi }.min() ?? 0
			let maxMidi = midiNotes.map { $0.midi }.max() ?? 0
			midiRangeAbsolute = (min: minMidi, max: maxMidi)
		} else {
			midiRange = nil
			midiRangeAbsolute = nil
		}
	}
	
	deinit {
		stopTutorialTimer()
	}
}
