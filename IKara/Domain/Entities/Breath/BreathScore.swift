//
//  BreathScore.swift
//  IKara
//
//  Created by phutlq on 21/11/25.
//

struct BreathScoreResult {
    let parts: [BreathScore]
}

struct BreathScore: Codable {
    let id: Int
    var score: Int
}
