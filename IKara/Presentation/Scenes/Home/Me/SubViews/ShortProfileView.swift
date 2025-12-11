//
//  ShortProfileView.swift
//  IKara
//
//  Created by Hoang Minh Tien on 18/1/25.
//

import SwiftUI

struct ShortProfileView: View {
    let portraitImage: String
    let userName: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(portraitImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 25, height: 25)
                .clipShape(.circle)
            
            Text(userName)
                .font(.roboto(.bold, size: 20))
                .frame(height: 20)  
        }.frame( height: 25)
    }
}

#Preview {
    ShortProfileView(portraitImage: Img.portraitEx.desc, userName: "ABBC")
}
