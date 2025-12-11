//
//  MidiManager+TextProcessing.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 3/12/25.
//

import Foundation
import AudioKit

// MARK: - Text Processing & Decoding
extension MidiManager {
    /// Clean text by removing control characters and normalizing Unicode
    func cleanText(_ text: String) -> String {
        var cleaned = text.replacingOccurrences(of: "\0", with: "")
        
        // Loại bỏ các ký tự control (0x0001-0x001F) trừ newline và carriage return
        cleaned = String(cleaned.unicodeScalars.filter { scalar in
            let value = scalar.value
            // Giữ lại space, tab, newline, carriage return
            if value == 0x0020 || value == 0x0009 || value == 0x000A || value == 0x000D {
                return true
            }
            // Loại bỏ các control characters khác
            if value >= 0x0001 && value <= 0x001F {
                return false
            }
            return true
        })
        
        // Normalize Unicode
        cleaned = cleaned.precomposedStringWithCanonicalMapping
        
        return cleaned.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
    }
    
    /// Decode text from raw bytes using multiple encodings
    func decodeText(from rawBytes: [UInt8]) -> String? {
        // Thử UTF-16 encodings với raw data
        if let text = tryDecodeUTF16(rawBytes: rawBytes) {
            return text
        }
        
        // Thử UTF-16 encodings với trimmed data
        let trimmedData = rawBytes.reversed().drop(while: { $0 == 0 }).reversed()
        if let text = tryDecodeUTF16(rawBytes: Array(trimmedData)) {
            return text
        }
        
        // Thử các encoding khác với processed bytes
        let processedBytes = rawBytes.filter { $0 != 0 }
        if let text = tryDecodeWindowsEncodings(bytes: processedBytes) {
            return text
        }
        
        if let text = tryDecodeStandardEncodings(bytes: processedBytes) {
            return text
        }
        
        return nil
    }
    
    /// Thử decode UTF-16 (LE và BE)
    func tryDecodeUTF16(rawBytes: [UInt8]) -> String? {
        if let text = String(data: Data(rawBytes), encoding: .utf16LittleEndian),
           !text.isEmpty {
            return cleanText(text)
        }
        
        if let text = String(data: Data(rawBytes), encoding: .utf16BigEndian),
           !text.isEmpty {
            return cleanText(text)
        }
        
        return nil
    }
    
    /// Thử decode Windows encodings (1258, 1252)
    func tryDecodeWindowsEncodings(bytes: [UInt8]) -> String? {
        // Windows-1258 (Vietnamese)
        let cfEncoding1258 = CFStringEncoding(CFStringEncodings.windowsVietnamese.rawValue)
        let nsEncoding1258 = CFStringConvertEncodingToNSStringEncoding(cfEncoding1258)
        if nsEncoding1258 != 0,
           let text = String(bytes: bytes, encoding: String.Encoding(rawValue: UInt(nsEncoding1258))),
           !text.isEmpty {
            return cleanText(text)
        }
        
        // Windows-1252
        let cfEncoding1252 = CFStringEncoding(0x0C00)
        let nsEncoding1252 = CFStringConvertEncodingToNSStringEncoding(cfEncoding1252)
        if nsEncoding1252 != 0,
           let text = String(bytes: bytes, encoding: String.Encoding(rawValue: UInt(nsEncoding1252))),
           !text.isEmpty {
            return cleanText(text)
        }
        
        return nil
    }
    
    /// Thử decode standard encodings (ISO-8859-1, UTF-8)
    func tryDecodeStandardEncodings(bytes: [UInt8]) -> String? {
        if let text = String(bytes: bytes, encoding: .isoLatin1),
           !text.isEmpty {
            return cleanText(text)
        }
        
        if let text = String(bytes: bytes, encoding: .utf8),
           !text.isEmpty {
            return cleanText(text)
        }
        
        return nil
    }
    
    /// Extract text bytes from MIDI meta event
    func extractTextBytes(from metaEvent: MIDICustomMetaEvent) -> [UInt8]? {
        // Format: [0xFF, type, VLQ_length_bytes, ...text_data...]
        // metaEvent.length đã là độ dài của text, cần tìm vị trí bắt đầu text
        var textStartIndex = 2 // Bỏ qua 0xFF và type
        
        // Tìm vị trí kết thúc của VLQ length
        if metaEvent.data.count > 2 {
            for index in 2..<min(6, metaEvent.data.count) {
                if (metaEvent.data[index] & 0x80) == 0 {
                    textStartIndex = index + 1
                    break
                }
            }
        }
        
        // Lấy text data (length bytes sau VLQ)
        let rawTextBytes = Array(metaEvent.data.suffix(from: textStartIndex).prefix(metaEvent.length))
        return rawTextBytes.isEmpty ? nil : rawTextBytes
    }
    
    /// Find lyric text closest to the given time
    func findLyricForTime(_ time: TimeInterval, lyricsByTime: [TimeInterval: String]) -> String? {
        let tolerance: TimeInterval = 0.1
        let minTime = time - tolerance
        let maxTime = time + tolerance
        
        var closestLyric: (time: TimeInterval, text: String)?
        var minDiff: TimeInterval = Double.infinity
        
        for (lyricTime, text) in lyricsByTime {
            if lyricTime >= minTime && lyricTime <= maxTime {
                let diff = abs(lyricTime - time)
                if diff < minDiff {
                    minDiff = diff
                    closestLyric = (lyricTime, text)
                }
            }
        }
        
        return closestLyric?.text
    }
}
