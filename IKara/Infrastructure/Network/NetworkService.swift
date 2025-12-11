//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Combine
import Foundation

/// Network service class
public struct NetworkService {
    private let networkService: NetworkServiceProtocol

    init(_ networkService: NetworkServiceProtocol = AlamofireNetworkService()) {
        self.networkService = networkService
    }
}

extension NetworkService: NetworkServiceProtocol {
    
    /// Request API
    /// - Parameters:
    ///   - info: RequestInfo
    ///   - parameters: Parameters
    ///   - decodable: Response.Type
    /// - Returns: AnyPublisher<Response, NetworkError> 
    public func requestAPI<Parameters: Encodable, Response: Codable>(
        info: RequestInfo,
        parameters: Parameters,
        decodable: Response.Type
    ) -> AnyPublisher<Response, NetworkError> {
        return networkService.requestAPI(info: info, parameters: parameters, decodable: decodable)
    }

    public func download(url: URL, to destinationURL: URL? = nil) -> AnyPublisher<URL, NetworkError> {
        return networkService.download(url: url, to: destinationURL)
    }
    
    public func downloadWithProgress(
        url: URL,
        to destinationURL: URL? = nil
    ) -> AnyPublisher<(progress: Double, fileURL: URL?), NetworkError> {
        return networkService.downloadWithProgress(url: url, to: destinationURL)
    }
    
    public func uploadFile(request: URLRequest, data: Data) -> AnyPublisher<String, NetworkError> {
        return networkService.uploadFile(request: request, data: data)
    }
}
