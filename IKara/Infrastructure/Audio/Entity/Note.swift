//
//  Note.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 26/11/25.
//

import Foundation

// MARK: - DATA MODEL
struct Note: Identifiable, Hashable {
    let id = UUID()
    let startTime: TimeInterval
    let duration: TimeInterval
    let pitch: Int   // MIDI pitch 0–127
    let text: String? // Lyrics/text associated with this note
    
    var pitchNote: PitchValueOfNote {
        PitchValueOfNote.pitchNote(from: pitch)
    }
}

struct Position: Equatable, Identifiable {
    let id = UUID()
    var start: TimeInterval
    var end: TimeInterval
}

struct HitInfo: Equatable {
    var positions: [Position] // Danh sách các khoảng đã tô
}

struct MIDIInfo {
    let tempo: Double // BPM
    let notes: [Note]
    let minPitch: Int
    let maxPitch: Int
}
