import Foundation
import SwiftUI
import Combine

class EditProfileViewModel: ObservableObject {
    @Injected var profileUseCase: ProfileUsecase
    @Published var status: String = ""
    @Published var name: String = ""
    @Published var user: UserModel? = UserManager.shared.getCurrentUser()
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

    func updateHasChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedStatus = status.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let nameChanged = !trimmedName.isEmpty && trimmedName != (user?.name ?? "")
        let statusChanged = !trimmedStatus.isEmpty && trimmedStatus != (user?.signature ?? "")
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
            return
        }
        fetchState = .loading
        
        var avatar: String = ""
        if avatarFilePath != nil {
            uploadAvatar(pathFile: avatarFilePath ?? "")
        } else {
            avatar = UserManager.shared.getCurrentUser()?.profileImageLink ?? ""
            updateProfile(profileImageLink: avatar)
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
                self?.updateProfile(profileImageLink: url)
            }
            .store(in: &cancellables)
    }

    func updateProfile(profileImageLink: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedStatus = status.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let extraParams: [String: Any] = [
            "profileImageLink": profileImageLink,
            "signature": trimmedStatus,
            "name": trimmedName
        ]
        
        let requestParams = DeviceInfo.shared.toUserRequestMap(extra: extraParams)
        
        profileUseCase.updateProfile(params: requestParams)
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
                    self?.user?.name = trimmedName
                    self?.user?.signature = trimmedStatus
                    self?.user?.profileImageLink = profileImageLink
                    if self?.user != nil {
                        UserManager.shared.setCurrentUser(self?.user)
                    }
                    self?.fetchState = .fetched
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
    
    deinit {
        debounceWorkItem?.cancel()
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}
