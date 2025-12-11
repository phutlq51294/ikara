import SwiftUI

struct AvatarActionSheetView: View {
    var onCamera: () -> Void
    var onLibrary: () -> Void
    var onCancel: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture { onCancel() }
            VStack {
                Spacer()
                VStack(spacing: 18.h) {
                    Button(action: onCamera) {
                        Text(Localization.takePhoto.localizedString)
                            .font(.roboto(.regular, size: 16))
                            .kerning(0.28)
                            .foregroundColor(ColorDefine.gray3F3F3F.color)
                            .frame(maxWidth: .infinity)
                    }
                    Button(action: onLibrary) {
                        Text(Localization.chooseFromLibrary.localizedString)
                            .font(.roboto(.regular, size: 16))
                            .kerning(0.28)
                            .foregroundColor(ColorDefine.gray3F3F3F.color)
                            .frame(maxWidth: .infinity)
                    }
                    Button(action: onCancel) {
                        Text(Localization.cancel.localizedString)
                            .font(.roboto(.regular, size: 16))
                            .kerning(0.28)
                            .foregroundColor(ColorDefine.gray3F3F3F.color)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, -8.5.h)
                .frame(width: 414.w, height: 158.h)
                .background(Color.white)
                .cornerRadius(10, corners: [.topLeft, .topRight])
            }
            .edgesIgnoringSafeArea(.all)
            .frame(width: 414.w)
            .background(Color.clear)
        }
    }
}
