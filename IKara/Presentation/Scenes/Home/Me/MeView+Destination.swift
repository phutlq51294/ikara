import SwiftUI

// MARK: - Destination Views Extension
extension MeView {
    @ViewBuilder var destinationView: some View {
        switch viewModel.selectedOption {
        case .reportBug:
            ReportBugView(onTap: {
                viewModel.onBack()
            })
            .navigationBarBackButtonHidden(true)
            .hiddenNavigationBar()
        case .policy:
            PolicyView(
                onBack: {
                    viewModel.onBack()
                }
            ).navigationBarBackButtonHidden(true)
        case .logout:
            EmptyView()
        case .deleteAccount:
            if let deleteAccountViewModel = viewModel.deleteAccountViewModel {
                DeleteAccountView(
                    onBack: { value in
                        viewModel.onBack()
                        if value {
                            viewModel.handleLogout(application: application)
                        }
                    },
                    name: viewModel.userModel?.name ?? "",
                    id: String(viewModel.userModel?.uid ?? 0),
                    profileImage: viewModel.userModel?.profileImageLink ?? ""
                )
                .navigationBarBackButtonHidden(true)
                .hiddenNavigationBar()
                .environmentObject(deleteAccountViewModel)
            } else {
                EmptyView()
            }
        default:
            otherDestinationView
        }
    }
    
    @ViewBuilder var otherDestinationView: some View {
        switch viewModel.selectedNavigation {
        case .pitchRange:
            if let pitchRangeViewModel = viewModel.pitchRangeViewModel {
                PitchRangeView(
                    onSave: { pitchRange, _ in
                        viewModel.onBackPitchRange()
                        self.viewModel.pitchRange = pitchRange
                    },
                    onDismiss: {
                        viewModel.onBackPitchRange()
                    },
                    onBack: {
                        viewModel.pitchRangeViewModel = nil
                        viewModel.isPresented = false
                    }
                )
                .navigationBarBackButtonHidden(true)
                .environmentObject(pitchRangeViewModel)
            }
        case .editProfile:
            if let editProfileView = viewModel.editProfileViewModel {
                EditProfileView(
                    onBack: {
                        viewModel.isPresented = false
                        viewModel.editProfileViewModel = nil
                        viewModel.userModel = UserManager.shared.getCurrentUser()
                    }
                )
                .navigationBarBackButtonHidden(true)
                .environmentObject(editProfileView)
            } else {
                EmptyView()
            }
        default:
            EmptyView()
        }
    }
}
