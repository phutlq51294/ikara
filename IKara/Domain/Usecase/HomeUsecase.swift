//
//  LessonUsecase.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine

protocol HomeUsecase {
    func getSetting() -> AnyPublisher<Setting, Error> 
}

struct HomeUsecaseImpl: HomeUsecase {
   
    @Injected var repository: HomeRepository
    
    func getSetting() -> AnyPublisher<Setting, Error>  {
        repository.getSetting()
    }
    

}
