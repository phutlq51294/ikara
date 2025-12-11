//
//  SettingView.swift
//  IKara
//
//  Created by MTDU on 1/7/25.
//

import SwiftUI

struct SettingView: View {
    @Binding var showSetting: Bool
    @ObservedObject var viewModel: SettingViewModel
    @EnvironmentObject var mainViewModel: Application
    @State private var showReportBug: Bool = false
    @State private var showCleanup: Bool = false
    @State private var showCancelAccount: Bool = false
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        showSetting = false
                    }) {
                        Img.icBack.image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 11.w, height: 17.h)
                            .foregroundColor(.black)
                    }
                    Spacer()
                        .frame(width: 162.w)
                    Text(Localization.settings.localizedString)
                        .font(.roboto(.medium, size: 16.h))
                        .frame(height: 26.h)
                        .foregroundColor(.black)
                        .offset(x: -5, y: 2)
                    Spacer()
                }
                .padding(.horizontal, 14.w)
                .padding(.top, 64.5.h)
                
                VStack(alignment: .leading, spacing: 0) {
                    // Hỗ trợ
                    Text(Localization.support.localizedString)
                        .font(.roboto(.bold, size: 16.h))
                        .kerning(-0.24)
                        .foregroundColor(.black)
                    
                    Spacer()
                        .frame(height: 20.h)
                    
                    Button(action: {
                        showReportBug = true
                    }) {
                        Text(Localization.reportBug.localizedString)
                            .font(.roboto(.regular, size: 16.h))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 12)
                    }
                    
                    Spacer()
                        .frame(height: 7.h)
                    
                    Button(action: {
                        showCleanup = true
                    }) {
                        HStack {
                            Text(Localization.cleanup.localizedString)
                                .font(.roboto(.regular, size: 16.h))
                                .foregroundColor(.black)
                            Spacer()
                            Img.icArrow.image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 8.h, height: 14.h)
                                .offset(x: -0.5)
                        }
                        .padding(.vertical, 12.w)
                    }
                    
                    Spacer()
                        .frame(height: 7.h)
                    
                    Text("\(Localization.version.localizedString) \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")")
                        .font(.roboto(.regular, size: 16.h))
                        .foregroundColor(.black)
                        .padding(.vertical, 12.w)
                    
                    Spacer()
                        .frame(height: 19.h)
                    // Tài khoản
                    Text(Localization.account.localizedString)
                        .font(.roboto(.bold, size: 16.h))
                        .kerning(-0.24)
                        .foregroundColor(.black)
                    
                    Spacer()
                        .frame(height: 19.h)
                    
                    HStack {
                        Text(Localization.privacyPolicy.localizedString)
                            .font(.roboto(.regular, size: 16.h))
                            .foregroundColor(.black)
                        Spacer()
                        Img.icArrow.image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 8.h, height: 14.h)
                            .offset(x: -0.5)
                    }
                    .padding(.vertical, 12.w)
                    
                    Spacer()
                        .frame(height: 11.h)
                    
                    Button(action: {
                        showCancelAccount = true
                    }) {
                        HStack {
                            Text(Localization.cancelAccount.localizedString)
                                .font(.roboto(.regular, size: 16.h))
                                .foregroundColor(.black)
                            Spacer()
                            Img.icArrow.image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 8.h, height: 14.h)
                                .offset(x: -0.5)
                        }
                        .padding(.vertical, 12)
                    }
                    
                    Spacer()
                        .frame(height: 19.h)
                    
                    Button(action: {
                        viewModel.onLogoutButtonTapped()
                    }) {
                        Text(Localization.logout.localizedString)
                            .font(.roboto(.regular, size: 16.h))
                            .foregroundColor(Color.blue)
                    }
                }
                .padding(.horizontal, 16.w)
                .padding(.top, 19.5.h)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.white)
            .navigationBarHidden(true)
            .edgesIgnoringSafeArea(.all)

            // Hiển thị dialog khi cần
            if viewModel.showLogoutDialog {
                Color.black.opacity(0.1)
                    .edgesIgnoringSafeArea(.all)
                VStack {
                    LogoutDialogView(
                        onCancel: { viewModel.onCancelLogout() },
                        onConfirm: { viewModel.onConfirmLogout() }
                    )
                }
                .transition(.opacity)
            }
            
            // Hiển thị loading overlay
            if viewModel.isLoading {
                LoadingView()
            }
            
            // Hiển thị error message
            if let errorMessage = viewModel.errorMessage {
                Color.black.opacity(0.3)
                    .edgesIgnoringSafeArea(.all)
                VStack(spacing: 16.h) {
                    Text(Localization.error.localizedString)
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
                    
                    Text(errorMessage)
                        .font(.roboto(.regular, size: 14.h))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20.w)
                    
                    Button(action: {
                        viewModel.errorMessage = nil
                    }) {
                        Text(Localization.close.localizedString)
                            .font(.roboto(.medium, size: 16.h))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24.w)
                            .padding(.vertical, 8.h)
                            .background(Color.blue)
                            .cornerRadius(8.w)
                    }
                }
                .padding(24.w)
                .background(Color.black.opacity(0.8))
                .cornerRadius(12.w)
                .padding(.horizontal, 40.w)
                .transition(.opacity)
            }
            
            // Hiển thị ReportBugView
            if showReportBug {
                ReportBugView(onTap: {
                    showReportBug = false
                })
                .zIndex(1000)
            }
            
            // Hiển thị CleanupView
            if showCleanup {
                CleanupView(onBack: {
                    showCleanup = false
                })
                .zIndex(1000)
            }
            
            // Hiển thị CancelAccountView
//            if showCancelAccount {
//                CancelAccountView(
//                    onBack: {
//                        showCancelAccount = false
//                    },
//                    name: UserManager.shared.currentUser?.name ?? "Test User",
//                    id: UserManager.shared.currentUser?.uid.map { String($0) } ?? "888888",
//                    profileImage: UserManager.shared.profileImage
//                )
//                .zIndex(1000)
//            }
        }
    }
}

// MARK: - Preview
struct SettingView_Previews: PreviewProvider {
    static var previews: some View {
        @State var showSetting = false
        SettingView(
            showSetting: $showSetting, 
            viewModel: SettingViewModel(application: Application())
        )
        .environmentObject(Application())
    }
}
