import Combine

protocol ProfileRepository {
    
    func getMyProfile(param: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError>
    
    func deleteAccount(param: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError>
    
    func uploadAvatar(pathFile: String, fileName: String) -> AnyPublisher<String, NetworkError>
    
    func updateProfile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError>
    
    func updateProfileMobile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError>
    
    func setPitchRange(facebookId: String?, pitchRange: PitchRange?)
    
    func getPitchRange(facebookId: String?) -> AnyPublisher<PitchRange?, Error>
}
