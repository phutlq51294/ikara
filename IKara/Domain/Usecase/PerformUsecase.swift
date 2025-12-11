//
//  PerformUsecase.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import Foundation
import Combine

protocol PerformUsecase {
    func getPerformanceLessons() -> AnyPublisher<PerformanceResult?, Error>
    func uploadPerformanceLessons(fileName: String) -> AnyPublisher<Void, Error>
    
    func downloadBeat(
        urlStr: String,
        to destinationURL: URL
    ) -> AnyPublisher<
        (progress: Double, fileURL: URL?),
        NetworkError
    >
    
    func downloadMidi(urlStr: String, to destinationURL: URL) -> AnyPublisher<URL, NetworkError>
}

struct PerformUsecaseImpl: PerformUsecase {
    @Injected var repository: PerformanceRepository
    
    func getPerformanceLessons() -> AnyPublisher<PerformanceResult?, Error> {
        repository.getPerformanceLessons()
    }
    
    func uploadPerformanceLessons(fileName: String) -> AnyPublisher<Void, Error> {
        repository.uploadPerformanceLessons(fileName: fileName)
    }
    
    func downloadBeat(
        urlStr: String,
        to destinationURL: URL
    ) -> AnyPublisher<
        (progress: Double, fileURL: URL?),
        NetworkError
    > {
        repository.downloadBeat(urlStr: urlStr, to: destinationURL)
    }
    
    func downloadMidi(urlStr: String, to destinationURL: URL) -> AnyPublisher<URL, NetworkError> {
        repository.downloadMidi(urlStr: urlStr, to: destinationURL)
    }
}
