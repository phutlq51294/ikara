import Foundation
import Combine

/// Repository để gọi API lấy thông tin profile của user
struct ProfileRepositoryImpl: ProfileRepository {
    
    @Injected var apiClient: NetworkService
    @Injected var firebaseDB: FirebaseDatabaseService
    
    func getMyProfile(param: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError> {
        let urlString = APIEndpoints.getMyProfile.path
        let jsonString = try? JsonHelper.encodeJsonString(from: param)
        let encryptedParam = AppEncrypt.encryption(jsonString ?? "")
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        let requestInfo = RequestInfo(url: url, method: .post, asJson: false, customHeader: nil)
        let body = ParametersBody(parameters: encryptedParam)
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: body,
            decodable: NetworkData.self
        )
        
        return request.eraseToAnyPublisher()
    }
    
    func deleteAccount(param: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError> {
        let urlString = APIEndpoints.deleteAccount.path
        let jsonString = try? JsonHelper.encodeJsonString(from: param)
        let encryptedParam = AppEncrypt.encryption(jsonString ?? "")
        var components = URLComponents(string: urlString)
        components?.queryItems = [
            URLQueryItem(name: "parameters", value: encryptedParam)
        ]
        guard let url = components?.url else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()}
        let requestInfo = RequestInfo(url: url, method: .post, customHeader: nil)
        
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: Empty(),
            decodable: NetworkData.self
        )
        
        return request.eraseToAnyPublisher()
    }

    func uploadAvatar(
        pathFile: String,
        fileName: String
    ) -> AnyPublisher<String, NetworkError> {
            let fileURL = URL(fileURLWithPath: pathFile)
            guard let data = try? Data(contentsOf: fileURL) else {
                return Fail(error: NetworkError(
                    initialError: .invalidURL(url: pathFile),
                    backendError: nil
                )).eraseToAnyPublisher()
            }
            
            let rawFacebookId = UserManager.shared.getCurrentUser()?.facebookId ?? ""
            let facebookId = rawFacebookId.replacingOccurrences(of: "+", with: "")
            let timestamp = Int(Date().timeIntervalSince1970 * 1000)
            let key = "\(fileName)/\(facebookId)/thumbnail/\(timestamp).jpg"
            let config = UploadConfig.uploadImage()
            
            let request = MinioSigV4Helper.signedUploadRequest(
                data: data,
                key: key,
                config: config
            )
            
            return apiClient.uploadFile(request: request, data: data)
                .map { _ in
                    "https://data4.ikara.co/data/minio/\(config.bucket)/\(key)"
                }
                .eraseToAnyPublisher()
        }
    
    func updateProfile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError> {
        let urlString = APIEndpoints.updateUserInfo.path
        
        guard let jsonString = try? JsonHelper.encodeJsonStringFromDict(params) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: "Invalid params"),
                    backendError: nil
                )
            ).eraseToAnyPublisher()
        }
        
        let encryptedParam = AppEncrypt.encryption(jsonString)
        
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            ).eraseToAnyPublisher()
        }
        
        let requestInfo = RequestInfo(url: url, method: .post, asJson: false, customHeader: nil)
        let body = ParametersBody(parameters: encryptedParam)
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: body,
            decodable: NetworkData.self
        )
        
        return request.eraseToAnyPublisher()
    }
    
    func updateProfileMobile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError> {
        let urlString = APIEndpoints.updateUserInfoMobile.path
        
        guard let jsonString = try? JsonHelper.encodeJsonStringFromDict(params) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: "Invalid params"),
                    backendError: nil
                )
            ).eraseToAnyPublisher()
        }
        
        let encryptedParam = AppEncrypt.encryption(jsonString)
        
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            ).eraseToAnyPublisher()
        }
        
        let requestInfo = RequestInfo(url: url, method: .post, asJson: false, customHeader: nil)
        let body = ParametersBody(parameters: encryptedParam)
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: body,
            decodable: NetworkData.self
        )
        
        return request.eraseToAnyPublisher()
    }
    
    func setPitchRange(facebookId: String?, pitchRange: PitchRange?) {
        guard let pitchRange = pitchRange else { return }
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users = FirebaseEndpoints.Database.users.rawValue
        let profile = FirebaseEndpoints.Database.profile.rawValue
        // Set vào sub-path cụ thể, giống như setOpenNextRhythmPart set vào /rhythms/parts/{id}
        let endpoint = ikaraNew + users + "/\(facebookId ?? "")/" + profile
        _ = firebaseDB.setData(at: endpoint, data: pitchRange)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("[setPitchRange] Error: \(error)")
                    }
                },
                receiveValue: { _ in
                    print("[setPitchRange] Success:")
                }
            )
    }
    
    func getPitchRange(facebookId: String?) -> AnyPublisher<PitchRange?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue
        + FirebaseEndpoints.Database.users.rawValue + "/\(facebookId ?? "")/"
        + FirebaseEndpoints.Database.profile.rawValue
        return firebaseDB.fetchData(at: endpoint)
            .map { (dto: PitchRangeResultDTO?) in
                return dto?.toDomain()
            }
            .eraseToAnyPublisher()
    }
}
