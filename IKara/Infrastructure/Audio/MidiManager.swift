//
//  MidiManager.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 26/11/25.
//

import Foundation
import AudioKit

// MARK: - LYRICS GROUP INFO
struct LyricsGroupInfo: Identifiable {
    let id = UUID()
    let notes: [Note]
    
    // Computed properties
    var fullText: String {
        return notes.compactMap { $0.text }
            .joined(separator: " ")
            .replacingOccurrences(of: "/", with: "")
            .replacingOccurrences(of: "\\", with: "")
    }
    
    var startTime: TimeInterval {
        return notes.first?.startTime ?? 0
    }
    
    var endTime: TimeInterval {
        guard let lastNote = notes.last else { return 0 }
        return lastNote.startTime + lastNote.duration
    }
    
    var words: [(time: TimeInterval, text: String)] {
        return notes.compactMap { note in
            guard let text = note.text, !text.isEmpty else { return nil }
            return (time: note.startTime, text: text)
        }
    }
}

// MARK: - DELEGATE PROTOCOLS
protocol MidiDelegate: AnyObject {
    func midiDidParseNotes(
        _ notes: [Note],
        minPitch: Int,
        maxPitch: Int,
        tempo: Double,
        lyricsGroups: [LyricsGroupInfo]
    )
    func midiDidFailWithError(_ error: Error)
}

class MidiManager {
    weak var delegate: MidiDelegate?
    
    init() {}
    
    deinit {
        // Set delegate = nil để break bất kỳ reference nào còn lại
        delegate = nil
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}

// MARK: - Time Conversion
extension MidiManager {
    /// Convert tick → milliseconds đúng chuẩn MIDI
    /// Công thức: ms = (tick × 60000) / (PPQ × BPM)
    func ticksToMilliseconds(ticks: Double, ppq: Double, bpm: Double) -> Double {
        guard ppq > 0 && bpm > 0 else {
            return 0
        }
        return (ticks * 60_000.0) / (ppq * bpm)
    }
    
    /// Convert tick → seconds (từ milliseconds)
    func ticksToSeconds(ticks: Double, ppq: Double, bpm: Double) -> TimeInterval {
        let ms = ticksToMilliseconds(ticks: ticks, ppq: ppq, bpm: bpm)
        return ms / 1000.0
    }
}

// MARK: - MIDI Parsing Helpers
extension MidiManager {
    func readUInt32(from data: Data, position: inout Int) -> UInt32 {
        guard position + 4 <= data.count else { return 0 }
        let value = (UInt32(data[position]) << 24) |
                    (UInt32(data[position + 1]) << 16) |
                    (UInt32(data[position + 2]) << 8) |
                    UInt32(data[position + 3])
        position += 4
        return value
    }
    
    func readVariableLengthQuantity(from data: Data, position: inout Int) -> Int {
        var value: Int = 0
        var byte: UInt8 = 0
        
        repeat {
            guard position < data.count else { break }
            byte = data[position]
            position += 1
            value = (value << 7) | Int(byte & 0x7F)
        } while (byte & 0x80) != 0
        
        return value
    }
    
    /// Parse MIDI header và validate
    func parseMIDIHeader(data: Data, position: inout Int) -> Bool {
        guard position + 14 <= data.count else {
            print("❌ Invalid MIDI header")
            return false
        }
        
        let header = String(data: data.subdata(in: position..<position + 4), encoding: .ascii) ?? ""
        guard header == "MThd" else {
            print("❌ Invalid MIDI header")
            return false
        }
        
        position += 14
        return true
    }
}

// MARK: - Public API
extension MidiManager {
    /// Parse MIDI file and notify delegate
    func parse(url: URL) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                let midiFile = MIDIFile(url: url)
                
                guard let (ppq, tempo) = self.extractMIDIInfo(from: midiFile) else {
                    return
                }
                
                self.printMIDIInfo(ppq: ppq, tempo: tempo)
                
                let parseResult = self.parseNotesAndLyricsFromTicks(
                    url: url,
                    ppq: Double(ppq),
                    bpm: tempo
                )
                
                let notes = parseResult.notes
                let lyricsGroups = self.processLyricsGroups(from: notes)
                let (minPitch, maxPitch) = self.calculatePitchRange(from: notes)
                
                print("[MidiManager] Parsed \(notes.count) notes")
                
                DispatchQueue.main.async {
                    self.delegate?.midiDidParseNotes(
                        notes,
                        minPitch: minPitch - 5,
                        maxPitch: maxPitch + 5,
                        tempo: tempo,
                        lyricsGroups: lyricsGroups
                    )
                }
            } catch {
                self.handleParseError(error)
            }
        }
    }
    
    /// Extract PPQ và tempo từ MIDI file
    private func extractMIDIInfo(from midiFile: MIDIFile) -> (ppq: Int, tempo: Double)? {
        guard let ppq = midiFile.ticksPerBeat else {
            print("❌ Cannot read PPQ from MIDI file")
            DispatchQueue.main.async {
                self.delegate?.midiDidFailWithError(
                    NSError(
                        domain: "MidiManager",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Cannot read PPQ from MIDI file"]
                    )
                )
            }
            return nil
        }
        
        var tempo: Double = 120.0
        if let tempoTrack = midiFile.tempoTrack {
            tempo = Double(tempoTrack.tempo)
        }
        
        return (ppq, tempo)
    }
    
    /// In thông tin MIDI
    private func printMIDIInfo(ppq: Int, tempo: Double) {
        print("📊 MIDI Info:")
        print("   → PPQ: \(ppq)")
        print("   → BPM: \(String(format: "%.2f", tempo))")
    }
    
    /// Tính min/max pitch từ notes
    private func calculatePitchRange(from notes: [Note]) -> (min: Int, max: Int) {
        let pitches = notes.map { $0.pitch }
        let minPitch = pitches.min() ?? 40
        let maxPitch = pitches.max() ?? 80
        return (minPitch, maxPitch)
    }
    
    /// Xử lý lỗi khi parse
    private func handleParseError(_ error: Error) {
        print("❌ Error parsing MIDI: \(error)")
        DispatchQueue.main.async {
            self.delegate?.midiDidFailWithError(error)
        }
    }
}
