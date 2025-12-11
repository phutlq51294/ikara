//
//  EditProfileMobile.swift
//  IKara
//
//  Created by MTDU on 3/12/25.
//

import SwiftUI
import Combine
import UIKit

struct EditProfileMobileView: View {
    @EnvironmentObject var viewModel: EditProfileMobileViewModel
    let onComplete: VoidCallBack
    let onBack: VoidCallBack
    
    var body: some View {
        ZStack {
            LinearGradient.defaultBackground
                .edgesIgnoringSafeArea(.all)
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    
                    Button(action: {
                        viewModel.fetchState = .idle
                        UIApplication.shared.closeKeyboard()
                        viewModel.uploadInfor()
                    }) {
                        Text(Localization.save.localizedString)
                            .font(.roboto(.medium, size: 18))
                            .foregroundColor((viewModel.hasChanges) ? .white : .gray)
                    }
                    .disabled(!viewModel.hasChanges)
                }
                .padding(EdgeInsets(top: 21.h, leading: 12.w, bottom: 0, trailing: 16.w) )
                .padding(.top, ScreenUtils.legacyStackTopInset)
                
                ScrollView(.vertical, showsIndicators: false) {
                    Color.clear.frame(height: 41.h)
                    EditProfileMobileContentView(
                        viewModel: viewModel,
                    )
                    .padding(.top, 6.h)
                    .padding(.horizontal, 16.w)
                }
                .navigationBarTitle("")
                .simultaneousGesture(
                    TapGesture()
                        .onEnded { _ in
                            UIApplication.shared.closeKeyboard()
                        }
                )
                .zIndex(0)
            }
            .navigationBarHidden(true)
            .overlay(avatarActionSheetOverlay)
            .sheet(isPresented: $viewModel.showImagePicker) { imagePickerSheet }
            .alert(isPresented: $viewModel.showPermissionAlert) {
                Alert(
                    title: Text("Quyền truy cập máy ảnh bị từ chối" ),
                    message: Text("Vui lòng cho phép truy cập máy ảnh trong Cài đặt để chụp ảnh đại diện."),
                    primaryButton: .default(Text("Mở Cài đặt")) {
                        PermissionHelper.openAppSettings()
                    },
                    secondaryButton: .cancel(Text("Hủy"))
                )
            }
            .onDisappear {
                viewModel.cleanupOldAvatarFile()
            }
            
            if viewModel.isShowDialogConfirm {
                DialogView(
                    title: "Bạn có chắc chắn không cập nhật thông tin không?",
                    primaryButtonTitle: "Xác nhận",
                    primaryButtonTextColor: ColorDefine.blue19A4FA.color,
                    secondaryButtonTitle: "Huỷ",
                    secondaryButtonTextColor: ColorDefine.gray8D8D8D.color,
                    onPrimaryButtonTap: {
                        viewModel.fetchState = .idle
                        UIApplication.shared.closeKeyboard()
                        viewModel.uploadInfor()
                        viewModel.isShowDialogConfirm = false
                    },
                    onSecondaryButtonTap: {
                        viewModel.isShowDialogConfirm = false
                    }
                )
                .zIndex(1000)
            }
            if viewModel.fetchState == .loading {
                ZStack {
                    Color.black.opacity(0.3)
                    LoadingView()
                }
                .edgesIgnoringSafeArea(.all)
            }
        }
        .onValueChanged(of: viewModel.fetchState) { state in
            if state == .fetched {
                onComplete()
            }
        }
    }
    
    private var avatarActionSheetOverlay: some View {
        Group {
            if viewModel.showAvatarActionSheet {
                AvatarActionSheetView(
                    onCamera: {
                        viewModel.showAvatarActionSheet = false
                        PermissionHelper.checkCameraPermission { granted in
                            if granted {
                                viewModel.imagePickerSource = .camera
                                viewModel.showImagePicker = true
                            } else {
                                viewModel.permissionAlertType = .camera
                                viewModel.showPermissionAlert = true
                            }
                        }
                    },
                    onLibrary: {
                        viewModel.showAvatarActionSheet = false
                        viewModel.imagePickerSource = .photoLibrary
                        viewModel.showImagePicker = true
                    },
                    onCancel: {
                        viewModel.showAvatarActionSheet = false
                    }
                )
            }
        }
    }
    
    private var imagePickerSheet: some View {
        ImagePicker(sourceType: viewModel.imagePickerSource) { image in
            viewModel.setAvatarImage(image)
        }
    }
}

struct EditProfileMobileView_Previews: PreviewProvider {
    static var previews: some View {
        EditProfileMobileView(onComplete: {}, onBack: {}).environmentObject(EditProfileMobileViewModel())
    }
}
