import Foundation
import SwiftUI
import Combine

class EditProfileMobileViewModel: ObservableObject {
    @Injected var profileUseCase: ProfileUsecase
    @Published var status: String = ""
    @Published var name: String = ""
    @Published var user: UserModel?
    @Published var avatarFilePath: String?
    
    // Thêm properties để theo dõi giá trị ban đầu
    @Published var hasChanges: Bool = false
    @Published var showAvatarActionSheet = false
    @Published var isShowDialogConfirm = false
    private var cancellables = Set<AnyCancellable>()
    @Published var fetchState: AppFetchState = .idle
    
    @Published var showImagePicker = false
    @Published var imagePickerSource: UIImagePickerController.SourceType = .photoLibrary
    @Published var showPermissionAlert = false
    @Published var permissionAlertType: PermissionHelper.PermissionType = .camera
    
    private var debounceWorkItem: DispatchWorkItem?
    
    // Lưu password và facebookId từ login response
    private var password: String?
    private var facebookId: String?
    
    init(user: UserModel? = nil, password: String? = nil, facebookId: String? = nil) {
        self.user = user
        self.password = password
        self.facebookId = facebookId
    }

    func updateHasChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedStatus = status.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Kiểm tra thay đổi: khác với giá trị ban đầu (kể cả khi rỗng)
        let nameChanged = trimmedName != (user?.name ?? "")
        let statusChanged = trimmedStatus != (user?.signature ?? "")
        let avatarChanged = avatarFilePath != nil
        
        hasChanges = nameChanged || statusChanged || avatarChanged
    }

    func updateHasChangesDebounced(delay: TimeInterval = 0.3) {
        debounceWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.updateHasChanges()
        }
        
        debounceWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
    }
    
    func setAvatarImage(_ image: UIImage) {
        let fileName = FileManager.generateAvatarFileName()
        
        if let filePath = FileManager.saveImageToDocuments(image, fileName: fileName) {
            // Xóa file cũ nếu có
            cleanupOldAvatarFile()
            DispatchQueue.main.async {
                self.avatarFilePath = filePath
                self.updateHasChanges()
            }
        } else {
            print("Không thể lưu ảnh avatar")
        }
    }
    
    func uploadInfor() {
        guard fetchState == .idle else {
            print("[EditProfileMobileViewModel] uploadInfor: fetchState không phải idle, bỏ qua")
            return
        }
        
        // Kiểm tra xem có thay đổi nào không (kể cả khi xóa về rỗng)
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedStatus = status.trimmingCharacters(in: .whitespacesAndNewlines)
        let nameChanged = trimmedName != (user?.name ?? "")
        let statusChanged = trimmedStatus != (user?.signature ?? "")
        let avatarChanged = avatarFilePath != nil
        
        print("[EditProfileMobileViewModel] uploadInfor: Bắt đầu upload với nameChanged=\(nameChanged), statusChanged=\(statusChanged), avatarChanged=\(avatarChanged)")
        fetchState = .loading
        
        var avatar: String = ""
        if avatarFilePath != nil {
            uploadAvatar(pathFile: avatarFilePath ?? "")
        } else {
            avatar = user?.profileImageLink ?? ""
            updateProfileMobile(profileImageLink: avatar)
        }
    }
    
    func uploadAvatar(pathFile: String) {
        profileUseCase.uploadAvartar(pathFile: pathFile, fileName: "user")
            .sink { [weak self] completion in
                switch completion {
                case .finished:
                    break
                case .failure:
                    let errorMessage = "Không thể upload ảnh đại diện. Vui lòng kiểm tra kết nối mạng và thử lại."
                    self?.fetchState = .failed(errorMessage)
                    ToastUtils.showToastMessage(message: errorMessage)
                }
            } receiveValue: { [weak self] url in
                self?.updateProfileMobile(profileImageLink: url)
            }
            .store(in: &cancellables)
    }

    func updateProfileMobile(profileImageLink: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedStatus = status.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Đảm bảo user không nil
        guard let currentUser = user else {
            let errorMsg = "Không tìm thấy thông tin người dùng. Vui lòng thử lại."
            fetchState = .failed(errorMsg)
            ToastUtils.showToastMessage(message: errorMsg)
            return
        }
        
        // Kiểm tra xem có thay đổi thực sự không (kể cả khi xóa về rỗng)
        let nameChanged = trimmedName != (currentUser.name ?? "")
        let statusChanged = trimmedStatus != (currentUser.signature ?? "")
        let avatarChanged = profileImageLink != (currentUser.profileImageLink ?? "")
        
        print("[EditProfileMobileViewModel] updateProfileMobile: nameChanged=\(nameChanged), statusChanged=\(statusChanged), avatarChanged=\(avatarChanged)")
        print("[EditProfileMobileViewModel] updateProfileMobile: trimmedName='\(trimmedName)', currentName='\(currentUser.name ?? "")'")
        print("[EditProfileMobileViewModel] updateProfileMobile: trimmedStatus='\(trimmedStatus)', currentStatus='\(currentUser.signature ?? "")'")
        
        guard nameChanged || statusChanged || avatarChanged else {
            // Không có thay đổi nào, đánh dấu là fetched để đóng màn hình
            print("[EditProfileMobileViewModel] Không có thay đổi nào để cập nhật")
            fetchState = .fetched
            return
        }
        
        // Tạo user model với các thay đổi
        var userToUpdate = currentUser
        // Cập nhật name (kể cả khi rỗng nếu người dùng đã xóa)
        userToUpdate.name = trimmedName.isEmpty ? nil : trimmedName
        // Cập nhật signature (kể cả khi rỗng nếu người dùng đã xóa)
        userToUpdate.signature = trimmedStatus.isEmpty ? nil : trimmedStatus
        userToUpdate.profileImageLink = profileImageLink
        
        // Convert UserModel sang dictionary
        guard var userJson = try? JsonHelper.jsonObject(from: userToUpdate) as? [String: Any] else {
            let errorMsg = "Không thể tạo dữ liệu user. Vui lòng thử lại."
            fetchState = .failed(errorMsg)
            ToastUtils.showToastMessage(message: errorMsg)
            return
        }
        
        // Set gender mặc định là "male" (nam) trong dictionary
        userJson["gender"] = UserModel.male
        
        // Set birthday mặc định là 1/1/1970 (epoch milliseconds = 0)
        userJson["birthday"] = 0
        
        // Đảm bảo signature được lấy trực tiếp từ ô input (status property)
        // và gửi lên server (kể cả khi rỗng)
        // Tham khảo EditProfileViewModel: gửi trực tiếp signature từ input
        userJson["signature"] = trimmedStatus.isEmpty ? "" : trimmedStatus
        userJson["name"] = trimmedName.isEmpty ? "" : trimmedName
        
        // Tạo params theo format yêu cầu: user, password, facebookId
        var extraParams: [String: Any] = [
            "user": userJson
        ]
        
        // Thêm password và facebookId nếu có
        if let password = password {
            extraParams["password"] = password
        }
        
        if let facebookId = facebookId {
            extraParams["facebookId"] = facebookId
        }
        
        // Merge với device info
        let requestParams = DeviceInfo.shared.toUserRequestMap(extra: extraParams)
        
        // Debug: In ra params gửi lên server
        if let jsonString = try? JsonHelper.encodeJsonStringFromDict(requestParams) {
            print("[EditProfileMobileViewModel] ===== PARAMS GỬI LÊN SERVER =====")
            print("[EditProfileMobileViewModel] \(jsonString)")
            print("[EditProfileMobileViewModel] =================================")
        } else {
            print("[EditProfileMobileViewModel] Không thể encode params thành JSON string")
        }
        
        profileUseCase.updateProfileMobile(params: requestParams)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    self?.fetchState = .failed(error.message)
                    ToastUtils.showToastMessage(message: error.message)
                }
            } receiveValue: { [weak self] respone in
                if let status = respone.status, status == StatusApi.OK.status {
                    print("[EditProfileMobileViewModel] Cập nhật profile thành công, bắt đầu reload từ server")
                    // Sau khi cập nhật thành công, reload lại profile từ server để lấy dữ liệu mới nhất
                    self?.reloadProfileFromServer()
                } else {
                    let errorMsg = respone.message ?? "Không thể cập nhật thông tin. Vui lòng thử lại."
                    self?.fetchState = .failed(errorMsg)
                    ToastUtils.showToastMessage(message: errorMsg)
                }
            }
            .store(in: &cancellables)
    }
    
    /// Lấy filepath của ảnh avatar hiện tại
    func getAvatarFilePath() -> String? {
        return avatarFilePath
    }
    
    /// Xóa file ảnh avatar cũ nếu có
    func cleanupOldAvatarFile() {
        if let oldPath = avatarFilePath, FileManager.fileExists(at: oldPath) {
            FileManager.deleteFile(at: oldPath)
            print("Đã xóa file ảnh avatar cũ: \(oldPath)")
        }
    }
    
    /// Reload profile từ server sau khi cập nhật thành công
    /// Xóa cache cũ và lấy dữ liệu mới nhất
    private func reloadProfileFromServer() {
        print("[EditProfileMobileViewModel] Bắt đầu reload profile từ server")
        
        // Xóa cache cũ trong UserManager
        // Reset hasFetchedUserProfile để force reload
        // Note: UserManager không có public method để reset, nên ta sẽ reload trực tiếp
        
        let requestModel = DeviceInfo.shared.toUserRequestModel()
        profileUseCase.getMyProfile(userRequestModel: requestModel)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    print("[EditProfileMobileViewModel] Lỗi khi reload profile: \(error.message)")
                    // Ngay cả khi reload lỗi, vẫn đánh dấu là fetched để đóng màn hình
                    // User đã được cập nhật trên server
                    self?.fetchState = .fetched
                }
            } receiveValue: { [weak self] data in
                print("[EditProfileMobileViewModel] Reload profile thành công")
                
                // Cập nhật user mới từ server vào UserManager
                if let updatedUser = data.user {
                    UserManager.shared.setCurrentUser(updatedUser)
                    self?.user = updatedUser
                    print("[EditProfileMobileViewModel] Đã cập nhật user mới từ server: \(updatedUser.name ?? "")")
                } else {
                    print("[EditProfileMobileViewModel] Warning: Server không trả về user sau khi reload")
                }
                
                // Xóa cache avatar cũ nếu có
                self?.avatarFilePath = nil
                
                // Đánh dấu đã hoàn thành
                self?.fetchState = .fetched
            }
            .store(in: &cancellables)
    }
    
    deinit {
        debounceWorkItem?.cancel()
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}
