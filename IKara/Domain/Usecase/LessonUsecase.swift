//
//  LessonUsecase.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol LessonUsecase {
    func getLessons() -> AnyPublisher<LessonPartResult?, Error>
    func uploadLessons(fileName: String) -> AnyPublisher<Void, Error>
    func setLessonProgress(facebookId: String?, lesson: LessonProcess?)
    func getLessonProgress(facebookId: String?) -> AnyPublisher<LessonProcessPart?, Error>
}

struct LessonUsecaseImpl: LessonUsecase {
    @Injected var repository: LessonRepository
    
    func getLessons() -> AnyPublisher<LessonPartResult?, Error> {
        repository.getLessons()
    }
    
    func uploadLessons(fileName: String) -> AnyPublisher<Void, Error> {
        repository.uploadLessons(fileName: fileName)
    }
    
    func setLessonProgress(facebookId: String?, lesson: LessonProcess?) {
        repository.setLessonProgress(facebookId: facebookId, lesson: lesson)
    }
    
    func getLessonProgress(facebookId: String?) -> AnyPublisher<LessonProcessPart?, Error> {
        repository.getLessonProgress(facebookId: facebookId)
    }
}
