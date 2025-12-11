//
//  RecentAccountView.swift
//  IKara
//
//  Created by MTDU on 8/5/25.
//
import SwiftUI
import Foundation

struct RecentAccount: Identifiable, Codable {
    let id = UUID()
    let avatar: String // Lưu link ảnh
    let name: String
    let provider: UserModel.ProviderType
    var isRecent: Bool
    
    // Computed property để load ảnh từ URL
    var avatarImage: Image {
        return Img.avatar.image // Fallback image
    }
}

// Extension để thêm icon và iconSize cho UserModel.ProviderType
extension UserModel.ProviderType {
    var icon: Image {
        switch self {
        case .google: return Img.icGoogle.image
        case .facebook: return Img.icFBblue.image
        case .apple: return Img.icApple.image
        case .mobile: return Img.icMobileBlack.image
        }
    }
    
    var iconSize: CGSize {
        switch self {
        case .mobile:
            return CGSize(width: 5.62.h, height: 9.37.h)
        case .facebook:
            return CGSize(width: 11.9.h, height: 11.85.h)
        case .google:
            return CGSize(width: 11.44.h, height: 11.68.h)
        case .apple:
            return CGSize(width: 10.05.h, height: 11.68.h)
        }
    }
}

struct RecentAccountRow: View {
    let user: UserModel

    var body: some View {
        HStack {
            ZStack(alignment: .bottomTrailing) {
                NetworkImageView(
                    url: user.profileImageLink ?? "",
                    width: 44.h,
                    height: 44.h,
                    placeHolderImage: Img.Defauftavatar.image
                )
                    .clipShape(Circle())
                    .padding(.leading, 16.h)
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 15.h, height: 15.h)
                        .overlay(
                            Circle()
                                .stroke(Color(.black), lineWidth: 0.2.h)
                        )
                    RecentLoginType(from: user.authenticationMethod ?? "").icon
                        .resizable()
                        .frame(
                            width: RecentLoginType(from: user.authenticationMethod ?? "").iconSize.width,
                            height: RecentLoginType(from: user.authenticationMethod ?? "").iconSize.height
                        )
                }
                .offset(x: 0, y: 0)
            }
            Spacer().frame(width: 19.h)
            HStack(spacing: 13.w) {
                Text(user.name ?? "")
                    .font(.roboto(size: 18.h))
                    .kerning(-0.24)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            
            .frame(maxWidth: 220.h, alignment: .leading)
            Spacer()
        }
        .frame(width: 326.h, height: 70.h)
        .background(Color.white)
        .cornerRadius(35.h)
        .shadow(color: Color.black.opacity(0.03), radius: 2.h, x: 0, y: 1.h)
    }
}

enum RecentLoginType: String {
    case ZALO
    case FACEBOOK
    case PHONENUMBER
    case ACCOUNTKIT
    case GOOGLE
    case APPLEID
    
    init(from string: String) {
        self = RecentLoginType(rawValue: string.uppercased()) ?? .ACCOUNTKIT
    }
    
    var icon: Image {
        switch self {
        case .GOOGLE: return Img.icGoogle.image
        case .FACEBOOK: return Img.icFBblue.image
        case .APPLEID: return Img.icApple.image
        case .ZALO: return Img.icMobileBlack.image
        default:
            return Img.icMobileBlack.image
        }
    }
    var iconSize: CGSize {
        switch self {
        case .FACEBOOK:
            return CGSize(width: 11.9.h, height: 11.85.h)
        case .GOOGLE:
            return CGSize(width: 11.44.h, height: 11.68.h)
        case .APPLEID:
            return CGSize(width: 10.05.h, height: 11.68.h)
        default:
            return CGSize(width: 5.62.h, height: 9.37.h)
        }
    }
}
