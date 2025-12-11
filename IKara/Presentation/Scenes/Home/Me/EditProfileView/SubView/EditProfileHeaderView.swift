import SwiftUI

struct EditProfileHeaderView: View {
    let onBack: VoidCallBack
    let onSave: VoidCallBack
    let hasChanges: Bool
    
    var body: some View {
        HStack {
            Button(action: {
                onBack()
            }) {
                Img.icBackWhiteBG.image
                    .resizable()
                    .frame(width: 16.w, height: 16.w)
                    .foregroundColor(.white)
            }

            Spacer()
            
            Button(action: (hasChanges) ? onSave : {}) {
                Text(Localization.save.localizedString)
                    .font(.roboto(.medium, size: 18))
                    .foregroundColor((hasChanges) ? .white : .gray)
            }
            .disabled(!hasChanges)
        }
    }
}
