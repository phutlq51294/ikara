//
//  VoiceRangeDetector.swift
//  IKara
//
//  Created by Codex on 18/1/25.
//

import Foundation

struct VoiceRangeType {
    let name: String
    let description: String
}

struct VoiceRangeDefinition {
    let name: String
    let low: Int
    let high: Int
    let description: String
}

struct VoiceRangeMatch {
    let name: String
    let distance: Int
    let description: String
}

enum VoiceRangeDetector {
    static func detectVoiceRange(lowestMidi: Int, highestMidi: Int, isMale: Bool) -> VoiceRangeType {
        let ranges = isMale ? getMaleVoiceRanges() : getFemaleVoiceRanges()
        let bestMatch = findBestMatch(lowestMidi: lowestMidi, highestMidi: highestMidi, ranges: ranges)

        return VoiceRangeType(
            name: bestMatch?.name ?? "Unknown",
            description: bestMatch?.description ?? "Quãng giọng khoảng từ \(lowestMidi) đến \(highestMidi)."
        )
    }

    static func getMaleVoiceRanges() -> [VoiceRangeDefinition] {
        [
            VoiceRangeDefinition(
                name: "Bass",
                low: 40,
                high: 64,
                description: "Đây là quãng giọng Bass (Nam) – giọng trầm, dày, vang, " +
                    "thường phù hợp với nhạc cổ điển, ballad sâu lắng."
            ),
            VoiceRangeDefinition(
                name: "Baritone",
                low: 45,
                high: 69,
                description: "Đây là quãng giọng Baritone (Nam) – giọng nam phổ biến nhất, trung tính, " +
                    "ấm và dễ chịu, phù hợp với nhiều thể loại."
            ),
            VoiceRangeDefinition(
                name: "Tenor",
                low: 48,
                high: 72,
                description: "Đây là quãng giọng Tenor (Nam) – giọng cao, sáng, dễ nổi bật, " +
                    "phù hợp với pop, nhạc trẻ, nhạc kịch."
            ),
            VoiceRangeDefinition(
                name: "Countertenor",
                low: 52,
                high: 76,
                description: "Đây là quãng giọng Countertenor (Nam) – hiếm, rất cao, " +
                    "thường nghe giống giọng nữ, hay dùng trong nhạc cổ điển."
            )
        ]
    }

    static func getFemaleVoiceRanges() -> [VoiceRangeDefinition] {
        [
            VoiceRangeDefinition(
                name: "Contralto",
                low: 52,
                high: 76,
                description: "Đây là quãng giọng Contralto (Nữ) – giọng nữ trầm hiếm, dày, ấm, sâu, " +
                    "phù hợp với nhạc soul, jazz."
            ),
            VoiceRangeDefinition(
                name: "Mezzo-Soprano",
                low: 57,
                high: 81,
                description: "Đây là quãng giọng Mezzo-Soprano (Nữ) – giọng nữ trung bình, đầy đặn, " +
                    "dễ chịu, linh hoạt trong nhiều thể loại."
            ),
            VoiceRangeDefinition(
                name: "Soprano",
                low: 60,
                high: 96,
                description: "Đây là quãng giọng Soprano (Nữ) – giọng nữ cao, sáng, nổi bật, " +
                    "thường được chọn trong pop, cổ điển, opera."
            )
        ]
    }

    static func findBestMatch(lowestMidi: Int, highestMidi: Int, ranges: [VoiceRangeDefinition]) -> VoiceRangeMatch? {
        var bestMatch: VoiceRangeMatch?
        
        // Tính trung bình của quãng giọng đo được
        let detectedAverage = (lowestMidi + highestMidi) / 2

        for range in ranges {
            // Tính trung bình của quãng chuẩn
            let standardAverage = (range.low + range.high) / 2
            
            // Tính khoảng cách giữa hai trung bình
            let distance = abs(detectedAverage - standardAverage)

            if bestMatch == nil || distance < bestMatch!.distance {
                bestMatch = VoiceRangeMatch(
                    name: range.name,
                    distance: distance,
                    description: range.description
                )
            }
        }

        return bestMatch
    }
}
