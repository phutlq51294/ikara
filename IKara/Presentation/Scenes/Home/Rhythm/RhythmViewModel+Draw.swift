//
//  PracticeViewModel.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Foundation

// MARK: - Rhythm Constants
let beatWidth: CGFloat = 22.w
let beatHeight: CGFloat = 72.w

struct TimeSignature {
    let numerator: Int // Số phách trong một ô nhịp
    let denominator: Int // Loại nốt (4 = quarter note, 8 = eighth note)
    
    var beatsPerMeasure: Int {
        return numerator
    }
    
    var displayName: String {
        return "\(numerator)/\(denominator)"
    }
    
    static let fourFour = TimeSignature(numerator: 4, denominator: 4)
    static let threeFour = TimeSignature(numerator: 3, denominator: 4)
    static let sixEight = TimeSignature(numerator: 6, denominator: 8)
}

// MARK: - Beat Type
enum BeatType {
    case rest
    case beat
    case beatSub
}

// MARK: - User Beat với Offset
struct UserBeat: Identifiable {
    let id = UUID()
    let beatType: BeatType
    let offset: CGFloat // scrollOffset của ScrollView khi beat này được thêm vào
    let isPerfect: Bool // Đánh dấu beat này có phải perfect không
    
    init(beatType: BeatType, offset: CGFloat, isPerfect: Bool = false) {
        self.beatType = beatType
        self.offset = offset
        self.isPerfect = isPerfect
    }
}

// MARK: - Beat Accuracy
enum BeatAccuracy {
    case perfect // Hoàn hảo
    case early // Sớm hơn nhịp
    case late // Chậm nhịp
    case missed // Chậm nhịp
}

// MARK: - Measure Model
struct Measure : Equatable {
    let beats: [BeatType] // Array các beats trong một ô nhịp
    
    init(beats: [BeatType]) {
        self.beats = beats
    }
    
    // Helper để tạo measure từ string pattern
    // "rest,rest,rest,beat" hoặc "beat,beat,beat,beat" hoặc "beat,beatSub,beatSub,beatSub,beat"
    static func fromPattern(_ pattern: String) -> Measure {
        let beatStrings = pattern.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let beats = beatStrings.map { str -> BeatType in
            let lowercased = str.lowercased()
            if lowercased == "rest" {
                return .rest
            } else if lowercased == "beatsub" {
                return .beatSub
            } else {
                return .beat
            }
        }
        return Measure(beats: beats)
    }
}

// MARK: - RhythmPart Extension để parse pattern
extension RhythmPart {
    // Parse pattern string thành array of Measure
    // Format: "beat,rest,rest,rest;beat,beat,beat,beat;..."
    // Dấu , phân cách các beat trong 1 nhịp
    // Dấu ; phân cách các nhịp
    func parsePattern() -> [Measure] {
        let measureStrings = pattern.split(separator: ";").map { $0.trimmingCharacters(in: .whitespaces) }
        return measureStrings.map { Measure.fromPattern(String($0)) }
    }
    
    // Tính timeSignature dựa vào số beats trong measure đầu tiên
    var timeSignature: TimeSignature {
        let measures = parsePattern()
        guard let firstMeasure = measures.first else {
            return .fourFour // Default
        }
        let beatsPerMeasure = firstMeasure.beats.count
        
        // Xác định time signature dựa vào số beats
        switch beatsPerMeasure {
        case 3:
            return .threeFour
        case 6:
            return .sixEight
        default:
            return .fourFour
        }
    }
}

struct BeatInfo {
    let type: BeatType
    var mainIndex: Int?   // index của beat/rest trong timeline chính
}
