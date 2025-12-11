//
//  HomeRepository.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol HomeRepository {
    func getSetting() -> AnyPublisher<Setting, Error> 
}
