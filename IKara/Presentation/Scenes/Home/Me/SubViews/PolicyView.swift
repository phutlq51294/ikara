//
//  PolicyView.swift
//  IKara
//
//  Created by Phien on 24/11/25.
//
import SwiftUI

struct PolicyView: View {
    let onBack: VoidCallBack
    var body: some View {
        VStack {
            headerView
            WebView(url: URL(string: "https://www.ikara.co/news/ikaracms/news/2025/11/24/ikara-hoc-hat-chinh-sach/") ?? URL(fileURLWithPath: ""))
                .edgesIgnoringSafeArea(.bottom)
                .navigationBarTitle("")
                .navigationBarHidden(true)
        }
        .padding(.top, ScreenUtils.legacyStackTopInset)
    }
    
    var headerView: some View {
        HStack {
            Button(action: {
                onBack()
            }) {
                Img.icBack.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: 10.w, height: 16.w)
                    .padding(.leading, 13.w)
            }
            
            Text(Localization.privacyPolicy.localizedString)
                .font(.roboto(.medium, size: 16))
                .foregroundColor(.black)
                .padding(.leading, 11.w)
            Spacer()
        }
        .padding(.top, 22.w)
    }
}
