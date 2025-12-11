import SwiftUI

struct HeaderView: View {
    let onTap: VoidCallBack
    let title: String
    
    var body: some View {
        HStack {
            Button(action: {
                onTap()
            }) {
                Img.icBackWhiteBG.image
                    .resizable()
                    .frame(width: 16.w, height: 16.w)
                    .foregroundColor(.white)
                    .padding(.leading, 13.w)
            }
            
            Text(title)
                .font(.roboto(.medium, size: 16))
                .foregroundColor(.white)
                .padding(.leading, 11.w)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 22.h)
    }
}
