//
//  MidiManager+LyricsProcessing.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 3/12/25.
//

import SwiftUI

// MARK: - Lyrics Processing
extension MidiManager {
    /// Xử lý notes thành các nhóm để hiển thị
    func processLyricsGroups(from notes: [Note]) -> [LyricsGroupInfo] {
        let maxWidth = calculateMaxWidth()
        let notesWithText = filterNotesWithText(notes)
        let allGroups = groupNotesBySentence(notesWithText)
        let result = splitGroupsByWidth(allGroups, maxWidth: maxWidth)
        
        return result.sorted { $0.startTime < $1.startTime }
    }
    
    /// Tính chiều rộng tối đa cho lyrics
    func calculateMaxWidth() -> CGFloat {
        let screenWidth = ScreenUtils.width
        return screenWidth * 3 / 4 - 40
    }
    
    /// Lọc notes có text
    func filterNotesWithText(_ notes: [Note]) -> [Note] {
        return notes.filter { $0.text != nil && !($0.text?.isEmpty ?? true) }
    }
    
    /// Nhóm notes thành các câu (từ \ đến \ hoặc / đến /)
    func groupNotesBySentence(_ notes: [Note]) -> [[Note]] {
        var allGroups: [[Note]] = []
        var currentGroup: [Note] = []
        
        for note in notes {
            guard let text = note.text else { continue }
            let cleaned = text.trimmingCharacters(in: CharacterSet(charactersIn: "\\/"))
            
            if text.hasPrefix("\\") || text.hasPrefix("/") {
                if !currentGroup.isEmpty {
                    allGroups.append(currentGroup)
                }
                
                let cleanedNote = createCleanedNote(note: note, cleanedText: cleaned)
                currentGroup = cleanedNote.text != nil ? [cleanedNote] : []
            } else {
                if !cleaned.isEmpty {
                    let cleanedNote = createCleanedNote(note: note, cleanedText: cleaned)
                    currentGroup.append(cleanedNote)
                }
            }
        }
        
        if !currentGroup.isEmpty {
            allGroups.append(currentGroup)
        }
        
        return allGroups
    }
    
    /// Tạo note với text đã cleaned
    func createCleanedNote(note: Note, cleanedText: String) -> Note {
        return Note(
            startTime: note.startTime,
            duration: note.duration,
            pitch: note.pitch,
            text: cleanedText.isEmpty ? nil : cleanedText
        )
    }
    
    /// Chia các nhóm thành các phần nhỏ hơn dựa trên chiều rộng màn hình
    func splitGroupsByWidth(_ groups: [[Note]], maxWidth: CGFloat) -> [LyricsGroupInfo] {
        let font = UIFont.systemFont(ofSize: 24, weight: .medium)
        var result: [LyricsGroupInfo] = []
        
        for group in groups {
            let sortedGroup = group.sorted { $0.startTime < $1.startTime }
            let parts = splitGroupIntoParts(sortedGroup, maxWidth: maxWidth, font: font)
            
            for part in parts {
                let sortedPart = part.sorted { $0.startTime < $1.startTime }
                guard !sortedPart.isEmpty else { continue }
                result.append(LyricsGroupInfo(notes: sortedPart))
            }
        }
        
        return result
    }
    
    /// Chia một nhóm thành các phần dựa trên chiều rộng
    func splitGroupIntoParts(
        _ group: [Note],
        maxWidth: CGFloat,
        font: UIFont
    ) -> [[Note]] {
        var allParts: [[Note]] = []
        var currentPart: [Note] = []
        var currentLineWidth: CGFloat = 0
        
        for note in group {
            guard let text = note.text else { continue }
            let wordWithSpace = text + " "
            let wordWidth = wordWithSpace.size(withAttributes: [.font: font]).width
            
            if currentLineWidth + wordWidth > maxWidth && !currentPart.isEmpty {
                allParts.append(currentPart)
                currentPart = [note]
                currentLineWidth = wordWidth
            } else {
                currentPart.append(note)
                currentLineWidth += wordWidth
            }
        }
        
        if !currentPart.isEmpty {
            allParts.append(currentPart)
        }
        
        allParts.sort { part1, part2 in
            let time1 = part1.first?.startTime ?? 0
            let time2 = part2.first?.startTime ?? 0
            return time1 < time2
        }
        
        return allParts
    }
}
