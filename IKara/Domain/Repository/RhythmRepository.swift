//
//  LessonRepository.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol RhythmRepository {
    func getRhythms(facebookId: String?) -> AnyPublisher<RhythmPartResult?, Error>
    func setRhythmScore(facebookId: String?, rhythmPart: RhythmPart?)
    func setOpenNextRhythmPart(facebookId: String?, rhythmPart: RhythmPart?)
}
