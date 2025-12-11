//
//  Lesson.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Foundation

struct RhythmPartResult {
    let parts: [RhythmPart]
}

struct RhythmPart: Encodable {
    let id: Int
    let title: String
    let pattern: String
    var score: Int
    var status: String
}

enum StatusLesson: String {
    case ready = "READY"
    case locked = "LOCKED"
}
