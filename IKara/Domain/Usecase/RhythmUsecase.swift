//
//  LessonUsecase.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol RhythmUsecase {
    func getRhythms(facebookId: String?) -> AnyPublisher<RhythmPartResult?, Error>
    func setRhythmScore(facebookId: String?, rhythmPart: RhythmPart?)
    func setOpenNextRhythmPart(facebookId: String?, rhythmPart: RhythmPart?)
}

struct RhythmUsecaseImpl: RhythmUsecase {
    @Injected var repository: RhythmRepository
    
    func getRhythms(facebookId: String?) -> AnyPublisher<RhythmPartResult?, Error> {
        repository.getRhythms(facebookId: facebookId)
    }
    
    func setRhythmScore(facebookId: String?, rhythmPart: RhythmPart?) {
        repository.setRhythmScore(facebookId: facebookId, rhythmPart: rhythmPart)
    }
    
    func setOpenNextRhythmPart(facebookId: String?, rhythmPart: RhythmPart?) {
        repository.setOpenNextRhythmPart(facebookId: facebookId, rhythmPart: rhythmPart)
    }
}
