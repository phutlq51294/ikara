//
//  MidiManager+NoteParsing.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 3/12/25.
//

import Foundation

// MARK: - Notes and Lyrics Parsing
extension MidiManager {
    /// Parse notes và lyrics từ ticks cùng lúc (tránh trùng lặp)
    func parseNotesAndLyricsFromTicks(
        url: URL,
        ppq: Double,
        bpm: Double
    ) -> (notes: [Note], lyricsByTime: [TimeInterval: String]) {
        var notes: [Note] = []
        var lyricsByTime: [TimeInterval: String] = [:]
        
        guard let midiData = try? Data(contentsOf: url) else {
            print("❌ Cannot read MIDI data from URL")
            return ([], [:])
        }
        
        let ticksToSeconds: (Int) -> TimeInterval = { ticks in
            return self.ticksToSeconds(ticks: Double(ticks), ppq: ppq, bpm: bpm)
        }
        
        print("\n=== PARSING NOTES AND LYRICS FROM TICKS ===")
        
        var position = 0
        guard parseMIDIHeader(data: midiData, position: &position) else {
            return ([], [:])
        }
        
        var trackIndex = 0
        while position < midiData.count {
            guard let trackResult = parseTrack(
                data: midiData,
                position: &position,
                trackIndex: trackIndex,
                ticksToSeconds: ticksToSeconds,
                lyricsByTime: &lyricsByTime
            ) else {
                break
            }
            
            notes.append(contentsOf: trackResult.notes)
            trackIndex += 1
        }
        
        notes.sort { $0.startTime < $1.startTime }
        
        print("[MidiManager] Parsed \(notes.count) notes and \(lyricsByTime.count) lyrics")
        print("=== END PARSING ===\n")
        
        return (notes: notes, lyricsByTime: lyricsByTime)
    }
    
    /// Parse một track và trả về notes
    func parseTrack(
        data: Data,
        position: inout Int,
        trackIndex: Int,
        ticksToSeconds: (Int) -> TimeInterval,
        lyricsByTime: inout [TimeInterval: String]
    ) -> (notes: [Note], trackLength: Int)? {
        guard position + 8 <= data.count else { return nil }
        
        let trackHeader = String(data: data.subdata(in: position..<position + 4), encoding: .ascii) ?? ""
        guard trackHeader == "MTrk" else { return nil }
        
        position += 4
        let trackLength = readUInt32(from: data, position: &position)
        let trackEnd = position + Int(trackLength)
        let trackStartPosition = position
        
        var accumulatedTicks: Int = 0
        var runningStatus: UInt8 = 0
        var activeNotes: [UInt8: (startTicks: Int, vel: UInt8)] = [:]
        var trackMaxTicks: Int = 0
        var notes: [Note] = []
        
        while position < trackEnd && position < data.count {
            let deltaTicks = readVariableLengthQuantity(from: data, position: &position)
            accumulatedTicks += deltaTicks
            trackMaxTicks = max(trackMaxTicks, accumulatedTicks)
            
            guard position < data.count else { break }
            
            let statusByte = data[position]
            
            if statusByte == 0xFF {
                parseMetaEvent(
                    data: data,
                    position: &position,
                    accumulatedTicks: accumulatedTicks,
                    trackIndex: trackIndex,
                    ticksToSeconds: ticksToSeconds,
                    lyricsByTime: &lyricsByTime
                )
            } else {
                let noteResult = parseNoteEvent(
                    data: data,
                    position: &position,
                    statusByte: statusByte,
                    runningStatus: &runningStatus,
                    accumulatedTicks: accumulatedTicks,
                    activeNotes: &activeNotes,
                    lyricsByTime: lyricsByTime,
                    ticksToSeconds: ticksToSeconds
                )
                
                if let note = noteResult.note {
                    notes.append(note)
                }
            }
        }
        
        // Xử lý các note chưa được đóng
        let unclosedNotes = createNotesFromUnclosed(
            activeNotes: activeNotes,
            trackMaxTicks: trackMaxTicks,
            lyricsByTime: lyricsByTime,
            ticksToSeconds: ticksToSeconds
        )
        notes.append(contentsOf: unclosedNotes)
        
        position = trackStartPosition + Int(trackLength)
        
        return (notes: notes, trackLength: Int(trackLength))
    }
    
    /// Parse meta event (lyrics/text)
    func parseMetaEvent(
        data: Data,
        position: inout Int,
        accumulatedTicks: Int,
        trackIndex: Int,
        ticksToSeconds: (Int) -> TimeInterval,
        lyricsByTime: inout [TimeInterval: String]
    ) {
        position += 1
        guard position < data.count else { return }
        
        let metaType = data[position]
        position += 1
        
        if metaType == 0x01 || metaType == 0x05 {
            let textLength = readVariableLengthQuantity(from: data, position: &position)
            
            guard position + textLength <= data.count else { return }
            
            let textBytes = Array(data.subdata(in: position..<position + textLength))
            position += textLength
            
            if let decodedText = decodeText(from: textBytes), !decodedText.isEmpty {
                let time = ticksToSeconds(accumulatedTicks)
                lyricsByTime[time] = decodedText
                
                let eventType = metaType == 0x05 ? "LYRIC" : "TEXT"
                print("[\(String(format: "%.2f", time))s] [\(eventType)] Track \(trackIndex): \(decodedText)")
            }
        } else {
            let metaLength = readVariableLengthQuantity(from: data, position: &position)
            position += metaLength
        }
    }
    
    /// Parse note event (NoteOn/NoteOff)
    func parseNoteEvent(
        data: Data,
        position: inout Int,
        statusByte: UInt8,
        runningStatus: inout UInt8,
        accumulatedTicks: Int,
        activeNotes: inout [UInt8: (startTicks: Int, vel: UInt8)],
        lyricsByTime: [TimeInterval: String],
        ticksToSeconds: (Int) -> TimeInterval
    ) -> (note: Note?, positionDelta: Int) {
        var eventStatus = statusByte
        
        if (statusByte & 0x80) != 0 {
            runningStatus = statusByte
            eventStatus = statusByte
        } else if runningStatus != 0 {
            eventStatus = runningStatus
            position -= 1
        } else {
            position += 1
            return (nil, 1)
        }
        
        let eventType = eventStatus & 0xF0
        
        if eventType == 0x90 {
            return handleNoteOn(
                data: data,
                position: &position,
                accumulatedTicks: accumulatedTicks,
                activeNotes: &activeNotes,
                lyricsByTime: lyricsByTime,
                ticksToSeconds: ticksToSeconds
            )
        } else if eventType == 0x80 {
            return handleNoteOff(
                data: data,
                position: &position,
                accumulatedTicks: accumulatedTicks,
                activeNotes: &activeNotes,
                lyricsByTime: lyricsByTime,
                ticksToSeconds: ticksToSeconds
            )
        } else {
            return handleOtherMIDIEvents(data: data, position: &position, eventType: eventType)
        }
    }
    
    /// Xử lý NoteOn event
    func handleNoteOn(
        data: Data,
        position: inout Int,
        accumulatedTicks: Int,
        activeNotes: inout [UInt8: (startTicks: Int, vel: UInt8)],
        lyricsByTime: [TimeInterval: String],
        ticksToSeconds: (Int) -> TimeInterval
    ) -> (note: Note?, positionDelta: Int) {
        guard position + 2 < data.count else {
            position += 1
            return (nil, 1)
        }
        
        let noteNumber = data[position + 1]
        let velocity = data[position + 2]
        position += 3
        
        if velocity > 0 {
            activeNotes[noteNumber] = (accumulatedTicks, velocity)
            return (nil, 3)
        } else {
            // NoteOn với velocity = 0 được coi là NoteOff
            if let noteStart = activeNotes[noteNumber] {
                let note = createNote(
                    noteNumber: noteNumber,
                    startTicks: noteStart.startTicks,
                    endTicks: accumulatedTicks,
                    lyricsByTime: lyricsByTime,
                    ticksToSeconds: ticksToSeconds
                )
                activeNotes.removeValue(forKey: noteNumber)
                return (note, 3)
            }
            return (nil, 3)
        }
    }
    
    /// Xử lý NoteOff event
    func handleNoteOff(
        data: Data,
        position: inout Int,
        accumulatedTicks: Int,
        activeNotes: inout [UInt8: (startTicks: Int, vel: UInt8)],
        lyricsByTime: [TimeInterval: String],
        ticksToSeconds: (Int) -> TimeInterval
    ) -> (note: Note?, positionDelta: Int) {
        guard position + 2 < data.count else {
            position += 1
            return (nil, 1)
        }
        
        let noteNumber = data[position + 1]
        position += 3
        
        if let noteStart = activeNotes[noteNumber] {
            let note = createNote(
                noteNumber: noteNumber,
                startTicks: noteStart.startTicks,
                endTicks: accumulatedTicks,
                lyricsByTime: lyricsByTime,
                ticksToSeconds: ticksToSeconds
            )
            activeNotes.removeValue(forKey: noteNumber)
            return (note, 3)
        }
        
        return (nil, 3)
    }
    
    /// Xử lý các MIDI events khác
    func handleOtherMIDIEvents(
        data: Data,
        position: inout Int,
        eventType: UInt8
    ) -> (note: Note?, positionDelta: Int) {
        if eventType == 0xA0 || eventType == 0xB0 || eventType == 0xE0 {
            position += 3
            return (nil, 3)
        } else if eventType == 0xC0 || eventType == 0xD0 {
            position += 2
            return (nil, 2)
        } else {
            position += 1
            return (nil, 1)
        }
    }
    
    /// Tạo Note từ thông tin ticks
    func createNote(
        noteNumber: UInt8,
        startTicks: Int,
        endTicks: Int,
        lyricsByTime: [TimeInterval: String],
        ticksToSeconds: (Int) -> TimeInterval
    ) -> Note {
        let durationTicks = endTicks - startTicks
        let startTime = ticksToSeconds(startTicks)
        let duration = ticksToSeconds(durationTicks)
        let lyricText = findLyricForTime(startTime, lyricsByTime: lyricsByTime)
        
        return Note(
            startTime: startTime,
            duration: duration,
            pitch: Int(noteNumber),
            text: lyricText
        )
    }
    
    /// Tạo notes từ các active notes chưa được đóng
    func createNotesFromUnclosed(
        activeNotes: [UInt8: (startTicks: Int, vel: UInt8)],
        trackMaxTicks: Int,
        lyricsByTime: [TimeInterval: String],
        ticksToSeconds: (Int) -> TimeInterval
    ) -> [Note] {
        var notes: [Note] = []
        
        for (note, noteStart) in activeNotes {
            let startTicks = noteStart.startTicks
            let endTicks = trackMaxTicks
            let durationTicks = max(0, endTicks - startTicks)
            
            let startTime = ticksToSeconds(startTicks)
            let duration = ticksToSeconds(durationTicks)
            let lyricText = findLyricForTime(startTime, lyricsByTime: lyricsByTime)
            
            notes.append(Note(
                startTime: startTime,
                duration: duration,
                pitch: Int(note),
                text: lyricText
            ))
        }
        
        return notes
    }
}
