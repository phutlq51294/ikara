//
//  PracticeUsecase.swift
//  IKara
//
//  Created by Admin on 17/11/25.
//
import Combine

protocol PracticeUsecase {
	func getPractices(facebookId: String?)
    -> AnyPublisher<PracticeListResult?, Error>
    
    func setPracticeScore(facebookId: String, practice: Practice)
    func setOpenNextPracticePart(facebookId: String?, practice: Practice?)
}

final class PracticeUsecaseImpl: PracticeUsecase {

	@Injected var repository: PracticeRepository

	func getPractices(facebookId: String?)
	-> AnyPublisher<PracticeListResult?, Error> {
        repository.getPractices(facebookId: facebookId)
	}

	func setPracticeScore(facebookId: String, practice: Practice) {
		repository.setPracticeScore(facebookId: facebookId, practice: practice)
	}
    
    func setOpenNextPracticePart(facebookId: String?, practice: Practice?) {
        repository.setOpenNextPracticePart(facebookId: facebookId, practice: practice)
    }
}
