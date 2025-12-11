//
//  ProfileView.swift
//  IKara
//
//  Created by Hoang Minh Tien on 6/1/25.
//

import SwiftUI

struct ProfileView: View {
    let portraitImage: UIImage?
    let userName: String
    let userId: String
    var onEditAvatar: (() -> Void)?
    
    var body: some View {
        HStack {
            HStack(spacing: 0) {
                ZStack {
                    if let image = portraitImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60.w, height: 60.w)
                            .clipShape(.circle)
                    } else {
                        Img.Defauftavatar.image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60.w, height: 60.w)
                            .clipShape(.circle)
                    }
                    VStack {
                        Spacer()
                        Button(action: {
                            onEditAvatar?()
                        }) {
                            Img.icEdit.image
                                .resizable()
                                .frame(width: 15.91.w, height: 19.5.w)
                                .padding(.bottom, 6.5.w)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                VStack(alignment: .leading, spacing: 8.w) {
                    Text(userName)
                        .font(.roboto(.bold, size: 20.w))
                        .kerning(-0.24.w)
                        .frame(height: 20.w)
                    Text(String(format: Localization.userIdPrefix.localizedString, userId))
                        .font(.roboto(.regular, size: 16.w))
                        .kerning(-0.24.w)
                        .frame(height: 19.w)
                        .foregroundColor(.secondary)
                }
                .padding(.leading, 15.w)
                .padding(.top, 1.w)
            }.frame( height: 60.w)
            Spacer()
        }
    }
}

#Preview {
    ProfileView(portraitImage: nil, userName: "ABBC", userId: "1234567")
}
