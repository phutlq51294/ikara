//
//  ExampleRepositoryImpl.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Foundation
import Combine

struct ExampleRepositoryImpl: ExampleRepository {
    @Injected var apiClient: NetworkService
    
    func getExamples() -> AnyPublisher<ExamplesPage, NetworkError> {
        let urlString = APIEndpoints.examples.path
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        let requestInfo = RequestInfo(url: url, method: .get, customHeader: nil)
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: Empty(),
            decodable: ExamplesResponseDTO.self
        ).map {
            $0.toDomain()
        }
        return request.eraseToAnyPublisher()
    }
}
