//
//  ExampleRepository.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Combine

protocol ExampleRepository {
    /// getExample
    func getExamples() -> AnyPublisher<ExamplesPage, NetworkError>
}
