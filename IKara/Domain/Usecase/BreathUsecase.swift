//
//  LessonUsecase.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol BreathUsecase {
    func getBreaths(userId: String) -> AnyPublisher<[BreathWrapper], Error>
    func setBreathScore(userId: String, breathScore: BreathScore?)
    func getBreathScore(userId: String, id: Int) -> AnyPublisher<Int, Error>
}

struct BreathUsecaseImpl: BreathUsecase {
    @Injected var repository: BreathRepository
    
    func getBreaths(userId: String) -> AnyPublisher<[BreathWrapper], Error> {
        repository.getBreathsWithScore(userId: userId)
    }
    
    func setBreathScore(userId: String, breathScore: BreathScore?) {
        repository.setBreathScore(userId: userId, breathScore: breathScore)
    }
    
    func getBreathScore(userId: String, id: Int) -> AnyPublisher<Int, Error> {
        repository.getBreathScore(userId: userId, id: id)
    }
}
