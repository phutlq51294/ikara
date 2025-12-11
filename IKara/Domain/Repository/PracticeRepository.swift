//
//  PracticeRepository.swift
//  IKara
//
//  Created by Admin on 18/11/25.
//
import Combine

protocol PracticeRepository {
    func getPractices(facebookId: String?) -> AnyPublisher<PracticeListResult?, Error>
    func getPracticesScore(facebookId: String?) -> AnyPublisher<PracticeListResult?, Error>
    func getPracticesTitle() -> AnyPublisher<PracticeListResult?, Error>
	func setPracticeScore(facebookId: String?, practice: Practice?)
    func setOpenNextPracticePart(facebookId: String?, practice: Practice?)
}
