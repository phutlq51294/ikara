import Combine

protocol ProfileUsecase {
    func getMyProfile(userRequestModel: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError>
    
    func deleteAccount(userRequestModel: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError>
    
    func uploadAvartar(pathFile: String, fileName: String) -> AnyPublisher<String, NetworkError>
    
    func updateProfile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError>
    
    func updateProfileMobile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError>
    
    func setPitchRange(facebookId: String?, pitchRange: PitchRange?)
    
    func getPitchRange(facebookId: String?) -> AnyPublisher<PitchRange?, Error>
}

struct ProfileUsecaseImpl: ProfileUsecase {
    
    @Injected var repository: ProfileRepository
    
    func getMyProfile(userRequestModel: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError> {
        repository.getMyProfile(param: userRequestModel)
    }
    
    func deleteAccount(userRequestModel: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError> {
        repository.deleteAccount(param: userRequestModel)
    }
    
    func uploadAvartar(pathFile: String, fileName: String) -> AnyPublisher<String, NetworkError> {
        repository.uploadAvatar(pathFile: pathFile, fileName: fileName)
    }
    
    func updateProfile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError> {
        repository.updateProfile(params: params)
    }
    
    func updateProfileMobile(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError> {
        repository.updateProfileMobile(params: params)
    }
    
    func setPitchRange(facebookId: String?, pitchRange: PitchRange?) {
        repository.setPitchRange(facebookId: facebookId, pitchRange: pitchRange)
    }
    
    func getPitchRange(facebookId: String?) -> AnyPublisher<PitchRange?, Error> {
        repository.getPitchRange(facebookId: facebookId)
    }
}
