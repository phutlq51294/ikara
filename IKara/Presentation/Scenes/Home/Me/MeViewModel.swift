//
//  MeViewModel.swift
//  IKara
//
//  Created by Hoang Minh Tien on 17/1/25.
//

import SwiftUI
import Combine

class MeViewModel: ObservableObject {
    @Injected private var socialLoginUsecase: SocialLoginUsecase
    private var cancellables = Set<AnyCancellable>()
    
    @Injected var profileUseCase: ProfileUsecase
    @Published var userModel: UserModel? = UserManager.shared.getCurrentUser()
    @Published var isShowDialogLogout: Bool = false
    @Published var isPresented = false
    var selectedOption: OptionViewType?
    @Published var selectedNavigation: NavigationProfileType?
    @Published var deleteAccountViewModel: DeleteAccountViewModel?
    @Published var pitchRangeViewModel: PitchRangeViewModel?
    @Published var editProfileViewModel: EditProfileViewModel?
    @Published var isPresentedPitchRange = false
    @Published var isLoggingOut = false
    @Published var logoutErrorMessage: String?
    @Published var pitchRange: PitchRange?
    
    func initialize() {
        LogEvent.logEvent(
            nameEvent: EventName.screenView.name,
            parameters: ["screen_name": "Ikara_Trang_Ca_Nhan"]
        )
        getPitchRange()
    }
    
    func getPitchRange() {
        profileUseCase.getPitchRange(facebookId: userModel?.facebookId)
            .sink { completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    print("breathParts error \(error)")
                }
            } receiveValue: { [weak self] pitchRange in
                guard let self else { return }
                self.pitchRange = pitchRange
            }
            .store(in: &cancellables)
    }
    func onTap(tappedType: OptionViewType) {
        selectedOption = tappedType
        isPresented = true
    }
    
    func onTapSupport() {
        if let url = URL(string: ExternalURLType.MessengerApp.getURL),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            if let webUrl = URL(string: ExternalURLType.MessengerWeb.getURL) {
                UIApplication.shared.open(webUrl)
            }
        }
    }
    
    func getGender(_ pitchRange: PitchRange) -> String {
        if pitchRange.gender == VoiceType.male.id {
            return "\(pitchRange.pitchRange) (\(Localization.genderMale.localizedString))"
        } else if pitchRange.gender == VoiceType.female.id {
            return "\(pitchRange.pitchRange) (\(Localization.genderFemale.localizedString))"
        }
        return ""
    }
    
    func onCancelLogout() {
        isShowDialogLogout = false
    }
    
    func onConfirmLogout(application: Application) {
        isShowDialogLogout = false
        isLoggingOut = true
        logoutErrorMessage = nil
        
        socialLoginUsecase.logout()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    guard let self else { return }
                    if case .failure(let error) = completion {
                        self.isLoggingOut = false
                        print("[MeViewModel] Logout lỗi: \(error.message)")
                        self.logoutErrorMessage = error.message
                        self.handleLogout(application: application)
                    }
                },
                receiveValue: { [weak self] state in
                    guard let self else { return }
                    self.isLoggingOut = false
                    if state.isSuccess && state.data?.status?.lowercased() == "ok" {
                        print("[MeViewModel] Logout thành công")
                    } else {
                        let message = state.data?.message ?? "Đăng xuất thất bại"
                        print("[MeViewModel] Logout thất bại: \(message)")
                        self.logoutErrorMessage = message
                    }
                    self.handleLogout(application: application)
                }
            )
            .store(in: &cancellables)
    }
    
    func handleLogout(application: Application) {
        application.page = .login
    }
    
    func onBack() {
        selectedOption = nil
        isPresented = false
    }
    
    func onBackPitchRange() {
        pitchRangeViewModel = nil
        isPresented = false
    }
    
    func onTapEditProfile() {
        isPresented = true
        selectedNavigation = .editProfile
        editProfileViewModel = EditProfileViewModel()
    }
    
    deinit {
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}
