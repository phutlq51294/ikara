//
//  LessonRepository.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol LessonRepository {
    func getLessons() -> AnyPublisher<LessonPartResult?, Error>
    func uploadLessons(fileName: String) -> AnyPublisher<Void, Error>
    func setLessonProgress(facebookId: String?, lesson: LessonProcess?)
    func getLessonProgress(facebookId: String?) -> AnyPublisher<LessonProcessPart?, Error>
}
