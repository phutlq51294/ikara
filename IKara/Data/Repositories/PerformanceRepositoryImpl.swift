//
//  PerformanceRepositoryImpl.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import Combine
import Foundation

struct PerformanceRepositoryImpl: PerformanceRepository {
    
    @Injected var firebaseDB: FirebaseDatabaseService
    @Injected var apiClient: NetworkService
    
    func getPerformanceLessons() -> AnyPublisher<PerformanceResult?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue + FirebaseEndpoints.Database.performances.rawValue
        return firebaseDB.fetchData(at: endpoint)
            .map { (dto: PerformanceResultDTO?) in
                dto?.toDomain()
            }
            .eraseToAnyPublisher()
    }
    
    func uploadPerformanceLessons(fileName: String) -> AnyPublisher<Void, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue + FirebaseEndpoints.Database.performances.rawValue
        return firebaseDB.uploadJSONFileDirectly(from: fileName, to: endpoint)
            .eraseToAnyPublisher()
    }
    
    func downloadBeat(
        urlStr: String,
        to destinationURL: URL
    ) -> AnyPublisher<(progress: Double, fileURL: URL?), NetworkError> {
        guard let url = URL(string: urlStr) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlStr),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        
        let request = apiClient.downloadWithProgress(url: url, to: destinationURL)
        return request.eraseToAnyPublisher()
    }
    
    func downloadMidi(urlStr: String, to destinationURL: URL) -> AnyPublisher<URL, NetworkError> {
        guard let url = URL(string: urlStr) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlStr),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        
        let request = apiClient.download(url: url, to: destinationURL)
        return request.eraseToAnyPublisher()
    }
}
