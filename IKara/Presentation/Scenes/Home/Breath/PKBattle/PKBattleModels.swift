//
//  PKBattleModels.swift
//  IKara
//
//  Created by Kilo Code on 13/12/2024.
//

import Foundation

// MARK: - PK Player Model
struct PKPlayer: Identifiable {
    let id = UUID()
    let name: String
    let avatar: String
    let level: Int
    let winRate: Int
    var score: Int = 0
    var isReady: Bool = false
}

// MARK: - PK Battle State
enum PKBattleState {
    case lobby
    case searching
    case matchFound
    case preparing
    case singing
    case evaluating
    case result
}

// MARK: - Breath Exercise for PK
struct PKBreathExercise: Identifiable {
    let id = UUID()
    let type: String
    let duration: Int
    let difficulty: String
    var isSelected: Bool = false
}