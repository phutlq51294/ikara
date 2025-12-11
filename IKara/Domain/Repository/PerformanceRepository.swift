//
//  PerformanceRepository.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import Combine
import SwiftUI

protocol PerformanceRepository {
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
