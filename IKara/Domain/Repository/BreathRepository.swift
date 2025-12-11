//
//  LessonRepository.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol BreathRepository {
    func getBreathsWithScore(userId: String) -> AnyPublisher<[BreathWrapper], Error>
    func setBreathScore(userId: String, breathScore: BreathScore?)
    func getBreathScore(userId: String, id: Int) -> AnyPublisher<Int, Error>
}
