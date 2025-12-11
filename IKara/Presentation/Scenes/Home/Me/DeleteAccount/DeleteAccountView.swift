import SwiftUI
import Foundation

struct DeleteAccountView: View {
    @EnvironmentObject var viewModel: DeleteAccountViewModel
    let onBack: ValueCallback<Bool>
    var name: String
    var id: String
    var profileImage: String?
    
    var body: some View {
        ZStack {
            ColorDefine.purple170E42.color
                .edgesIgnoringSafeArea(.all)
            VStack(alignment: .leading, spacing: 0) {
                HeaderView(
                    onTap: {
                        if viewModel.isStep2 {
                            viewModel.isStep2 = false
                        } else {
                            onBack(false)
                        }
                    },
                    title: Localization.cancelAccountTitle.localizedString
                )
                
                userInfo.padding(.top, 15)
                
                if viewModel.isStep2 {
                    ConfirmStep2View(
                        onConfirm: {
                            viewModel.deleteAccount(onSuccess: {
                                onBack(true)
                            })
                        },
                        onBack: {
                            viewModel.isStep2 = false
                        }
                    )
                } else {
                    ConfirmationContentView(
                        selectedOption1: $viewModel.selectedOption1,
                        selectedOption2: $viewModel.selectedOption2,
                        selectedOption3: $viewModel.selectedOption3,
                        selectedOption4: $viewModel.selectedOption4,
                        selectedOption5: $viewModel.selectedOption5,
                        onNext: { viewModel.isStep2 = true }
                    )
                }
            }
            .alert(isPresented: .constant(viewModel.errorMessage != nil)) {
                Alert(
                    title: Text(Localization.error.localizedString),
                    message: Text(viewModel.errorMessage ?? ""),
                    dismissButton: .default(Text(Localization.ok.localizedString)) {
                        viewModel.errorMessage = nil
                    }
                )
            }
            .padding(.top, ScreenUtils.legacyStackTopInset)
            if viewModel.fetchState == .loading {
                ZStack {
                    Color.black.opacity(0.3)
                    LoadingView()
                }.edgesIgnoringSafeArea(.all)
            }
        }
    }
    
    var userInfo: some View {
        VStack(spacing: 0) {
            if let image = profileImage {
                NetworkImageView(url: image, width: 70.w, height: 70.w)
                    .clipShape(Circle())
            } else {
                Img.Defauftavatar.image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70.h, height: 70.h)
                    .clipShape(Circle())
            }
            Spacer().frame(height: 8.h)
            Text(name)
                .font(.roboto(.medium, size: 16))
                .foregroundColor(.white)
            Text(String(format: Localization.userIdPrefix.localizedString, id))
                .font(.roboto(.regular, size: 14))
                .kerning(-0.24)
                .foregroundColor(.gray)
            Spacer().frame(height: 11.5.h)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }
}

struct CancelAccountView_Previews: PreviewProvider {
    static var previews: some View {
        DeleteAccountView(
            onBack: { _ in },
            name: "Trần Phương",
            id: "2533093",
            profileImage: "https://th.bing.com/th/id/R.cc1d6bb12f341b618f6d8d2632f2a78a?rik=8tekSpiFRq3jhg&riu=http%3a%2f%2fwww.pixelstalk.net%2fwp-content%2fuploads%2f2016%2f07%2fDownload-Free-Pictures-3840x2160.jpg&ehk=ZfChm9icVrVUFSnPnWsPaf7qOQGA9l1qj0BRZx4lTzE%3d&risl=&pid=ImgRaw&r=0"
        )
        .environmentObject(Application())
    }
}
