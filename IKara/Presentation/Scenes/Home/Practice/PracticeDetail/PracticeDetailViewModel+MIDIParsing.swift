import Foundation
import AudioKit

// MARK: - MIDI Parsing Extension
extension PracticeDetailViewModel {
	/// ✅ BƯỚC 2: Convert tick → milliseconds đúng chuẩn MIDI
	/// Công thức: ms = (tick × 60000) / (PPQ × BPM)
	/// - Parameters:
	///   - ticks: Số ticks từ MIDI event
	///   - ppq: PPQ (Pulses Per Quarter Note) - số tick trong 1 nốt đen
	///   - bpm: BPM (Beats Per Minute) - số nốt đen trong 1 phút
	/// - Returns: Thời gian tính bằng milliseconds
	func ticksToMilliseconds(ticks: Double, ppq: Double, bpm: Double) -> Double {
		guard ppq > 0 && bpm > 0 else {
			return 0
		}
		return (ticks * 60_000.0) / (ppq * bpm)
	}
	
	/// Convert tick → seconds (từ milliseconds)
	/// - Parameters:
	///   - ticks: Số ticks từ MIDI event
	///   - ppq: PPQ (Pulses Per Quarter Note)
	///   - bpm: BPM (Beats Per Minute)
	/// - Returns: Thời gian tính bằng seconds
	func ticksToSeconds(ticks: Double, ppq: Double, bpm: Double) -> Double {
		let ms = ticksToMilliseconds(ticks: ticks, ppq: ppq, bpm: bpm)
		return ms / 1000.0
	}
	
	/// Parse MIDI tracks từ ticks (đọc deltaTicks trực tiếp từ MIDI file)
	/// Cộng dồn deltaTicks giống Java, không dùng positionInBeats
	/// Vì không thể truy cập internal properties, parse MIDI file trực tiếp
	func parseMIDITracksFromTicks(file: MIDIFile, ppq: Double, bpm: Double) -> [PracticeNoteData] {
		var rawResult: [PracticeNoteData] = []
		var maxTicks: Int = 0
		
		// Hàm chuyển đổi ticks sang seconds
		let ticksToSeconds: (Int) -> Double = { ticks in
			return self.ticksToSeconds(ticks: Double(ticks), ppq: ppq, bpm: bpm)
		}
		
		// Parse MIDI file trực tiếp để lấy deltaTicks
		let midiName = practice.midiUrl.replacingOccurrences(of: ".mid", with: "")
		guard let url = Bundle.main.url(forResource: midiName, withExtension: "mid") else {
			return []
		}
		
		guard let midiData = try? Data(contentsOf: url) else {
			return []
		}
		
		// Parse MIDI file manually để lấy deltaTicks
		let parser = SimpleMIDIParser(midiData: midiData, ppq: Int(ppq))
		let parsedTracks = parser.parse()
		
		for trackEvents in parsedTracks {
			var activeNotes: [UInt8: (startTicks: Int, vel: UInt8)] = [:]
			let trackResult = processTrackEvents(
				trackEvents: trackEvents,
				activeNotes: &activeNotes,
				ticksToSeconds: ticksToSeconds
			)
			rawResult.append(contentsOf: trackResult.notes)
			maxTicks = max(maxTicks, trackResult.maxTicks)
			
			// Xử lý các note chưa được đóng (noteOff bị thiếu)
			let unclosedNotes = processUnclosedNotes(
				activeNotes: activeNotes,
				trackMaxTicks: trackResult.maxTicks,
				ticksToSeconds: ticksToSeconds
			)
			rawResult.append(contentsOf: unclosedNotes)
		}
		
		// Gán maxTicks vào self.totalTicks
		self.totalTicks = Double(maxTicks)
		
		return rawResult
	}
	
	/// Xử lý events trong một track
	func processTrackEvents(
		trackEvents: [ParsedMIDIEvent],
		activeNotes: inout [UInt8: (startTicks: Int, vel: UInt8)],
		ticksToSeconds: (Int) -> Double
	) -> (notes: [PracticeNoteData], maxTicks: Int) {
		var rawResult: [PracticeNoteData] = []
		var accumulatedTicks: Int = 0
		var trackMaxTicks: Int = 0
		
		for parsedEvent in trackEvents {
			let deltaTicks = parsedEvent.deltaTicks
			accumulatedTicks += deltaTicks
			trackMaxTicks = max(trackMaxTicks, accumulatedTicks)
			
			guard parsedEvent.isNoteEvent,
				  let midi = parsedEvent.noteNumber else {
				continue
			}
			
			let vel: UInt8 = parsedEvent.velocity
			let isNoteOn = parsedEvent.isNoteOn
			
			if isNoteOn && vel > 0 {
				activeNotes[midi] = (accumulatedTicks, vel)
			} else if !isNoteOn || vel == 0 {
				if let noteStart = activeNotes[midi] {
					let startTicks = noteStart.startTicks
					let endTicks = accumulatedTicks
					let durationTicks = endTicks - startTicks
					
					let startTime = ticksToSeconds(startTicks)
					let duration = ticksToSeconds(durationTicks)
					
					rawResult.append(
						PracticeNoteData(
							midi: Int(midi),
							startTime: startTime,
							duration: duration,
							realDuration: duration,
							velocity: noteStart.vel
						)
					)
					activeNotes.removeValue(forKey: midi)
				}
			}
		}
		
		return (notes: rawResult, maxTicks: trackMaxTicks)
	}
	
	/// Xử lý các note chưa được đóng (noteOff bị thiếu)
	func processUnclosedNotes(
		activeNotes: [UInt8: (startTicks: Int, vel: UInt8)],
		trackMaxTicks: Int,
		ticksToSeconds: (Int) -> Double
	) -> [PracticeNoteData] {
		var result: [PracticeNoteData] = []
		
		for (note, noteStart) in activeNotes {
			let startTicks = noteStart.startTicks
			let endTicks = trackMaxTicks
			let durationTicks = max(0, endTicks - startTicks)
			
			let startTime = ticksToSeconds(startTicks)
			let duration = ticksToSeconds(durationTicks)
			
			result.append(
				PracticeNoteData(
					midi: Int(note),
					startTime: startTime,
					duration: duration,
					realDuration: duration,
					velocity: noteStart.vel
				)
			)
		}
		
		return result
	}
	
	// Helper function để lấy tên note từ MIDI number
	func getNoteName(from midi: Int) -> String {
		let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
		let noteIndex = midi % 12
		let octave = (midi / 12) - 1
		return "\(noteNames[noteIndex])\(octave)"
	}
}
