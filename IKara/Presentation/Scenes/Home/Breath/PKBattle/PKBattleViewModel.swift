//
//  PKBattleViewModel.swift
//  IKara
//
//  Created by Kilo Code on 13/12/2024.
//

import Foundation
import Combine

class PKBattleViewModel: ObservableObject {
    @Published var battleState: PKBattleState = .lobby
    @Published var player: PKPlayer = PKPlayer(name: "Bạn", avatar: "😊", level: 15, winRate: 65)
    @Published var opponent: PKPlayer?
    @Published var winner: PKPlayer?
    @Published var onlineUsers: Int = 0
    @Published var exercises: [PKBreathExercise] = []
    @Published var selectedExercise: PKBreathExercise?
    
    init() {
        setupExercises()
        simulateOnlineUsers()
    }
    
    private func setupExercises() {
        exercises = [
            PKBreathExercise(type: "Hít thở sâu", duration: 10, difficulty: "Dễ"),
            PKBreathExercise(type: "Thở bụng", duration: 15, difficulty: "Trung bình"),
            PKBreathExercise(type: "Thở ngực", duration: 12, difficulty: "Dễ"),
            PKBreathExercise(type: "Thở kết hợp", duration: 20, difficulty: "Khó")
        ]
    }
    
    private func simulateOnlineUsers() {
        onlineUsers = Int.random(in: 150...300)
        
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.onlineUsers = Int.random(in: 150...300)
        }
    }
    
    func selectExercise(_ exercise: PKBreathExercise) {
        for index in exercises.indices {
            exercises[index].isSelected = exercises[index].id == exercise.id
        }
        selectedExercise = exercise
    }
    
    func startSearching() {
        guard selectedExercise != nil else { return }
        battleState = .searching
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 2.0...4.0)) {
            self.foundOpponent()
        }
    }
    
    private func foundOpponent() {
        let opponents = [
            PKPlayer(name: "Minh Anh", avatar: "🎤", level: 14, winRate: 62),
            PKPlayer(name: "Tuấn Kiệt", avatar: "🎵", level: 16, winRate: 68),
            PKPlayer(name: "Hương Giang", avatar: "🎶", level: 13, winRate: 59),
            PKPlayer(name: "Đức Phúc", avatar: "🎸", level: 17, winRate: 71),
            PKPlayer(name: "Bảo Trâm", avatar: "🎹", level: 15, winRate: 65),
            PKPlayer(name: "Quang Huy", avatar: "🎧", level: 18, winRate: 73),
            PKPlayer(name: "Thu Hà", avatar: "🎼", level: 12, winRate: 58),
            PKPlayer(name: "Văn Long", avatar: "🎺", level: 16, winRate: 69)
        ]
        
        opponent = opponents.randomElement()
        battleState = .matchFound
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.startPreparing()
        }
    }
    
    private func startPreparing() {
        battleState = .preparing
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.startSinging()
        }
    }
    
    private func startSinging() {
        battleState = .singing
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            self.startEvaluating()
        }
    }
    
    private func startEvaluating() {
        battleState = .evaluating
        
        player.score = Int.random(in: 75...95)
        opponent?.score = Int.random(in: 70...95)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.showResult()
        }
    }
    
    private func showResult() {
        if player.score > (opponent?.score ?? 0) {
            winner = player
        } else {
            winner = opponent
        }
        
        battleState = .result
    }
}