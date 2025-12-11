//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Alamofire
import Combine
import Foundation

struct AlamofireNetworkService {
    /// Create defalt session
    /// - Returns: Session
    static func defaultSession() -> Session {
        let configuration = URLSessionConfiguration.af.default
        let session = Session(configuration: configuration)
        return session
    }

    private let sessionManager: Session

    init(with session: Session = defaultSession()) {
        sessionManager = session
    }
}

extension AlamofireNetworkService: NetworkServiceProtocol {
    /// Request API
    /// - Parameters:
    ///   - info: RequestInfo
    ///   - parameters: Parameters
    ///   - decodable: Response.Type
    /// - Returns: AnyPublisher<Response, NetworkError>
    func requestAPI<Parameters: Encodable, Response: Codable>(
        info: RequestInfo,
        parameters: Parameters,
        decodable: Response.Type
    ) -> AnyPublisher<Response, NetworkError> {
        let httpMethod = getHTTPMethod(info.method)
        let backgroundQueue = DispatchQueue.global(qos: .background)
        let timeoutInterval: TimeInterval = 60
        let header = info.headers
        let afHeaders = convertHeaders(header)
        let jsonEncoder = JSONEncoder()
        // jsonEncoder.keyEncodingStrategy = .convertToSnakeCase

        var paramsEncoder: ParameterEncoder = JSONParameterEncoder(encoder: jsonEncoder)

        if httpMethod == Alamofire.HTTPMethod.get || !info.asJson {
            let encoder = URLEncodedFormEncoder()
            paramsEncoder = URLEncodedFormParameterEncoder(encoder: encoder)
        }
        var headerLogString = ParamMasquerader.maskHeaderLogString(
            parameters: afHeaders ?? Alamofire.HTTPHeaders()
        )

        let session = sessionManager.request(
            info.url,
            method: httpMethod,
            parameters: parameters,
            encoder: paramsEncoder,
            headers: afHeaders
        )
            .responseString { response in
                Logger.debug(message: "\(info.url) \n \(response.result)")
            }
            .validate(statusCode: 200..<300)
            .validate(contentType: [
                HTTPHeaderValue.applicationJson.rawValue,
                HTTPHeaderValue.textHTML.rawValue,
                HTTPHeaderValue.textPlain.rawValue
            ])
            .publishData()
            .tryMap { dataResponse -> Data in
                if let error = dataResponse.error {
                    throw error
                }
                guard let data = dataResponse.data else {
                    throw AFError.responseSerializationFailed(reason: .inputDataNilOrZeroLength)
                }
                return data
            }
            .tryMap { data -> Response in
                let result: Response = try tryToCatchError(from: data)
                return result
            }
            .mapError { error -> NetworkError in
                let networkError = getNetworkError(error)
                return networkError
            }
            .timeout(.seconds(timeoutInterval), scheduler: DispatchQueue.main) {
                .timeoutError
            }
        return session.eraseToAnyPublisher()
    }
    
    func download(
        url: URL,
        to destinationURL: URL? = nil
    ) -> AnyPublisher<URL, NetworkError> {
        
        var destination: DownloadRequest.Destination?
        
        if let destinationURL {
            destination = { _, _ in
                return (destinationURL, [.removePreviousFile, .createIntermediateDirectories])
            }
        }
        
        return Future<URL, NetworkError> { promise in
            self.sessionManager
                .download(url, to: destination)
                .response { response in
                    if let error = response.error {
                        promise(.failure(self.getNetworkError(error)))
                    } else if let fileURL = response.fileURL {
                        promise(.success(fileURL))
                    } else {
                        promise(.failure(.defaultError))
                    }
                }
        }
        .eraseToAnyPublisher()
    }
    
    func downloadWithProgress(
        url: URL,
        to destinationURL: URL? = nil
    ) -> AnyPublisher<(progress: Double, fileURL: URL?), NetworkError> {

        let subject = PassthroughSubject<(progress: Double, fileURL: URL?), NetworkError>()

        var destination: DownloadRequest.Destination?

        if let destinationURL {
            destination = { _, _ in
                return (destinationURL, [.removePreviousFile, .createIntermediateDirectories])
            }
        }

        let request = sessionManager.download(url, to: destination)

        request.downloadProgress { progress in
            subject.send((progress.fractionCompleted, nil))
        }

        request.response { response in
            if let error = response.error {
                subject.send(completion: .failure(self.getNetworkError(error)))
                return
            }

            if let fileURL = response.fileURL {
                subject.send((1.0, fileURL))
                subject.send(completion: .finished)
            } else {
                subject.send(completion: .failure(.defaultError))
            }
        }

        return subject
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func uploadFile(request: URLRequest, data: Data) -> AnyPublisher<String, NetworkError> {
        return Future<String, NetworkError> { promise in
            self.sessionManager.upload(data, with: request)
                .validate(statusCode: 200..<300)
                .response { response in
                    if let error = response.error {
                        promise(.failure(self.getNetworkError(error)))
                        return
                    }
                    
                    guard let httpResponse = response.response,
                          httpResponse.statusCode == 200,
                          let url = request.url else {
                        let uploadError = NSError(
                            domain: "Upload",
                            code: -2,
                            userInfo: [NSLocalizedDescriptionKey: "Upload thất bại"]
                        )
                        promise(.failure(NetworkError(
                            initialError: .sessionTaskFailed(error: uploadError),
                            backendError: nil
                        )))
                        return
                    }
                    
                    promise(.success(url.absoluteString))
                }
        }
        .eraseToAnyPublisher()
    }

    /// Convert `Error` response  to `NetworkError` type
    /// - Parameters:
    ///   - error:  `Error` response from Alamofire
    private func getNetworkError(_ error: Error) -> NetworkError {
        if let afError = error as? AFError {
            return NetworkError(initialError: afError, backendError: nil)
        } else if let networkError = error as? NetworkError {
            return networkError
        } else {
            return NetworkError(
                initialError: AFError.sessionTaskFailed(error: error),
                backendError: nil
            )
        }
    }

    /// Try to catch error decode
    /// - Parameter data: Data
    /// - Returns: Error
    private func tryToCatchError<R: Decodable>(from data: Data) throws -> R {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        if let backendError = try? decoder.decode(BackendError.self, from: data) {
            let networkError = NetworkError(initialError: nil, backendError: backendError)
            throw networkError
        } else {
            do {
                let result = try decoder.decode(R.self, from: data)
                return result
            } catch {
                let networkError = NetworkError(
                    initialError: .sessionTaskFailed(error: error),
                    backendError: nil
                )
                throw networkError
            }
        }
    }
}

private extension AlamofireNetworkService {
    /// Get HTTP Method
    /// - Parameter method: HTTPMethod
    /// - Returns: Alamofire.HTTPMethod
    func getHTTPMethod(_ method: HTTPMethod) -> Alamofire.HTTPMethod {
        let returnMethod: Alamofire.HTTPMethod
        switch method {
        case .get:
            returnMethod = .get
        case .post:
            returnMethod = .post
        case .put:
            returnMethod = .put
        case .patch:
            returnMethod = .patch
        case .delete:
            returnMethod = .delete
        }

        return returnMethod
    }

    /// Convert Headers
    /// - Parameter headers: HTTPHeader
    /// - Returns: Alamofire.HTTPHeaders
    func convertHeaders(_ headers: HTTPHeader?) -> Alamofire.HTTPHeaders? {
        guard let headers: HTTPHeader = headers else {
            return nil
        }
        return Alamofire.HTTPHeaders(headers)
    }
}
