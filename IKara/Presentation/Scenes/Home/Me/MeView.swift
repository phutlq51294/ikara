//
//  MeView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//
import SwiftUI
import Combine

struct MeView: View {
    @EnvironmentObject var viewModel: MeViewModel
    @EnvironmentObject var application: Application
    let onBack: VoidCallBack
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient.defaultBackground
                .edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack {
                    Color.clear.frame(height: 79.h)
                    infoUser
                    pitchRangeView
                    Color.clear.frame(height: 11.h)
                    optionVIew
                    Color.clear.frame(height: 40.h)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
            }
            
            headerView
            
            if viewModel.isShowDialogLogout {
                DialogView(
                    title: Localization.logoutTitle.localizedString,
                    primaryButtonTitle: Localization.confirm.localizedString,
                    primaryButtonTextColor: ColorDefine.blue19A4FA.color,
                    secondaryButtonTitle: Localization.cancel.localizedString,
                    secondaryButtonTextColor: ColorDefine.gray8D8D8D.color,
                    onPrimaryButtonTap: {
                        viewModel.onConfirmLogout(application: application)
                    },
                    onSecondaryButtonTap: {
                        viewModel.onCancelLogout()
                    }
                )
                .zIndex(1000)
            }
        }
        .navigationDestinationIfAvailable($viewModel.isPresented, destination: {
            destinationView
        })
        .hiddenNavigationBar()
        .onAppear {
            viewModel.initialize()
        }
    }
    
    var headerView: some View {
        Button(action: {
            onBack()
        }) {
            Img.icBackWhiteBG.image
                .resizable()
                .frame(width: 16.w, height: 16.w)
                .foregroundColor(.white)
                .padding(.leading, 16.w)
                .padding(.top, 24.h)
        }.padding(.top, ScreenUtils.legacyStackTopInset)
        .padding(.trailing, 10)
    }
    
    var infoUser: some View {
        VStack {
            avatarView
            Text(viewModel.userModel?.name ?? "")
                .font(.roboto(size: 20)
                    .weight(.bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.bottom, 0.5.h)
                .padding(.top, 14.5.h)
            
            Text("ID: \(String(viewModel.userModel?.uid ?? 0))")
                .font(.roboto(size: 16)
                    .weight(.regular))
                .foregroundColor(.gray)
                .lineLimit(1)
                .padding(.bottom, 2.h)
            
            Text(viewModel.userModel?.signature ?? "")
                .foregroundColor(.white)
                .font(
                    .roboto(size: 16)
                    .weight(.regular)
                )
            Color.clear.frame(height: 5.h)
        }.onTapGesture {
            viewModel.onTapEditProfile()
        }
    }
    
    var avatarView: some View {
        ZStack(alignment: .bottomTrailing) {
            if let profileImageLink = viewModel.userModel?.profileImageLink {
                NetworkImageView(
                    url: profileImageLink,
                    width: 120.w,
                    height: 120.w,
                    placeHolderImage: Img.Defauftavatar.image
                )
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(ColorDefine.purple372191.color)
                        .frame(width: 120.w, height: 120.w)
                    Img.icPerson.image
                        .resizable()
                        .frame(width: 49.w, height: 57.w)
                        .offset(y: -1)
                }
            }
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 36.w, height: 36.w)
                Img.icEditBlack.image
                    .resizable()
                    .frame(width: 18.w, height: 18.w)
                    .foregroundColor(.black)
            }
        }
    }
    
    var pitchRangeView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15)
                .fill(ColorDefine.purple372191.color)
                .frame(height: 66.w)
            HStack {
                Text(Localization.measureVoiceRange.localizedString)
                    .font(.roboto(size: 16)
                        .weight(.regular))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer()
                if let pitchRange = viewModel.pitchRange {
                    HStack {
                        Img.icMusicNote.image
                            .resizable()
                            .frame(width: 16.w, height: 16.w)
                        Text(viewModel.getGender(pitchRange))
                            .font(
                                .roboto()
                                .weight(.bold)
                            )
                            .lineLimit(1)
                            .foregroundColor(Color.white)
                    }
                }
                
                Img.icArrowWhite.image
                    .resizable()
                    .frame(
                        width: 10.w,
                        height: 10.w
                    )
            }.padding(.horizontal, 16)
        }.contentShape(Rectangle())
            .onTapGesture {
                viewModel.isPresented = true
                viewModel.selectedNavigation = .pitchRange
                viewModel.pitchRangeViewModel = PitchRangeViewModel()
            }
    }
    
    var optionVIew: some View {
        ForEach(OptionViewType.allCases, id: \.self) { type in
            OptionView(optionViewType: type, onTap: { tappedType in
                switch tappedType {
                case .reportBug, .policy:
                    viewModel.onTap(tappedType: tappedType)
                case .deleteAccount:
                    viewModel.onTap(tappedType: tappedType)
                    viewModel.deleteAccountViewModel = DeleteAccountViewModel()
                case .support:
                    viewModel.onTapSupport()
                case .logout:
                    viewModel.isShowDialogLogout = true
                default:
                    break
                }
            })
        }
    }
}

enum NavigationProfileType {
    case pitchRange
    case editProfile
}

#Preview {
    MeView(onBack: {}).environmentObject(MeViewModel())
}
