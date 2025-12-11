//
//  SpashView.swift
//  IKara
//
//  Created by MTDU on 24/11/25.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Img.imgSplash.image
                .resizable()
                .scaledToFill()
                .edgesIgnoringSafeArea(.all)
        }
    }
}

#Preview {
    SplashView()
}
