//
//  Lesson.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Foundation

struct BreathPartResult {
    let parts: [BreathPart]
}

struct BreathPart: Encodable {
    let id: Int
    let title: String
    let duration: Int
    let type: String
}
