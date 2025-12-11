//
//  ExampleUsecase.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Combine

protocol ExampleUsecase {
    func getExamples() -> AnyPublisher<ExamplesPage, NetworkError>
}

struct ExampleUsecaseImpl: ExampleUsecase {
    @Injected var repository: ExampleRepository
    
    func getExamples() -> AnyPublisher<ExamplesPage, NetworkError> {
        repository.getExamples()
    }
}
