//
//  FirebaseFunctionsService.swift
//  IKara
//
//  Created by admin on 12/11/25.
//

import Combine
import FirebaseFunctions

protocol FirebaseFunctionsService {
    func callFunction<T: Decodable>(
        name: String,
        parameters: [String: Any]
    ) -> AnyPublisher<T, Error>
}

final class FirebaseFunctionsServiceImpl: FirebaseFunctionsService {
    private let functions = Functions.functions()
    
    func callFunction<T: Decodable>(
        name: String,
        parameters: [String: Any]
    ) -> AnyPublisher<T, Error> {
        Future<T, Error> { [weak self] promise in
            self?.functions.httpsCallable(name).call(parameters) { result, error in
                if let error = error {
                    promise(.failure(error))
                    return
                }

                guard let data = result?.data else {
                    promise(.failure(NSError(domain: "No data", code: 0)))
                    return
                }

                do {
                    let jsonData = try JSONSerialization.data(withJSONObject: data)
                    let decoded = try JSONDecoder().decode(T.self, from: jsonData)
                    promise(.success(decoded))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}
