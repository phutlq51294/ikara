import SwiftUI

struct EditProfileContentView: View {
    @ObservedObject var viewModel: EditProfileViewModel
    
    var body: some View {
        VStack {
            avatar
            editName
                .padding(.top, 31.h)
            editStatus
                .padding(.top, 14.h)
        }
        .onAppear {
            viewModel.name = viewModel.user?.name ?? ""
            viewModel.status = viewModel.user?.signature ?? ""
        }
    }
    
    private var avatar: some View {
        
        ZStack(alignment: .bottomTrailing) {
            if let profileImageFile = viewModel.avatarFilePath {
                FileImageView(filePath: profileImageFile, width: 120.w, height: 120.w)
                    .clipShape(Circle())
            } else if let profileImageLink = viewModel.user?.profileImageLink {
                NetworkImageView(url: profileImageLink, width: 120.w, height: 120.w)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill( ColorDefine.purple372191.color)
                        .frame( width: 120.w, height: 120.w)
                    Img.icPerson.image
                        .resizable()
                        .frame( width: 49.w, height: 57.w)
                }
            }
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 36.w, height: 36.w)
                Img.icCameraGray.image
                    .resizable()
                    .frame(width: 18.w, height: 18.w)
                    .foregroundColor(.black)
            }
        }.onTapGesture {
            viewModel.showAvatarActionSheet = true
        }
    }
    
    var editName: some View {
        VStack(alignment: .leading) {
            Text(Localization.displayName.localizedString)
                .font(.roboto(.medium, size: 16))
                .foregroundColor(.white)
                .padding(.bottom, 4.5)
            ReportBugTextView(
                text: $viewModel.name,
                hintText: Localization.enterName.localizedString,
                font: UIFont.roboto(.regular, size: 16),
                textColor: UIColor.white,
                onTextChanged: { _ in
                    viewModel.updateHasChangesDebounced()
                }
            )
            .padding(.all, 12)
            .frame(height: 50)
            .background(Color.white.opacity(0.2))
            .cornerRadius(15)
            Text(Localization.notificationChangeName.localizedString)
                .font(.roboto(.regular, size: 14))
                .foregroundColor(ColorDefine.grayB6B6B6.color)
                .padding(.top, 1.h)
        }
    }
    
    var editStatus: some View {
        VStack(alignment: .leading) {
            Text(Localization.status.localizedString)
                .font(.roboto(.medium, size: 16))
                .foregroundColor(.white)
                .padding(.bottom, 4.h)
            ReportBugTextView(
                text: $viewModel.status,
                hintText: "\(Localization.enterStatusPlaceholder.localizedString)...",
                maxLength: 80,
                textInset: UIEdgeInsets(top: 2, left: 0, bottom: 2, right: 0),
                font: UIFont.roboto(.regular, size: 16),
                textColor: UIColor.white,
                onTextChanged: { _ in
                    viewModel.updateHasChangesDebounced()
                }
            )
                .padding(.all, 12)
                .frame(height: 68)
                .background(Color.white.opacity(0.22))
                .cornerRadius(15)
            Color.clear.frame(height: 1.h)
            HStack {
                Spacer()
                Text("\(viewModel.status.count)/80")
                    .font(.roboto(.regular, size: 16))
                    .foregroundColor(Color.gray)
                    .padding(.trailing, 12.w)
                    .padding(.bottom, 12.h)
            }
        }
    }
}

struct EditProfileContentViewPreview: PreviewProvider {
    static var previews: some View {
        EditProfileContentView(
            viewModel: EditProfileViewModel(),
        )
    }
}
