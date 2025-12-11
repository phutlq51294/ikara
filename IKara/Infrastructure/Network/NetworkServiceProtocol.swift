//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Alamofire
import Combine
import Foundation

/// NetworkServiceProtocol
public protocol NetworkServiceProtocol {
    /// Request api function
    /// - Returns: A publisher Data or Error
    func requestAPI<Parameters: Encodable, Response: Codable>(
        info: RequestInfo,
        parameters: Parameters,
        decodable: Response.Type
    ) -> AnyPublisher<Response, NetworkError>
    
    /// - Returns: A publisher Data or Error
    func download(url: URL, to destinationURL: URL?) -> AnyPublisher<URL, NetworkError>
    
    /// - Returns: A publisher Data or Error
    func downloadWithProgress(
        url: URL,
        to destinationURL: URL?
    ) -> AnyPublisher<(progress: Double, fileURL: URL?), NetworkError>
    
    /// Upload file function
    /// - Parameters:
    ///   - request: URLRequest for upload
    ///   - data: Data to upload
    /// - Returns: A publisher String or Error
    func uploadFile(request: URLRequest, data: Data) -> AnyPublisher<String, NetworkError>
}
