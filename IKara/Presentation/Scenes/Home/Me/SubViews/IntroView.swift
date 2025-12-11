//
//  IntroView.swift
//  IKara
//
//  Created by MTDU on 19/5/25.
//
import SwiftUI

struct IntroView: View {
    let intro: String
    var body: some View {
        Text(intro)
            .font(.roboto(.regular, size: 16.w))
            .kerning(-0.24.w)
            .frame(width: 382.w, alignment: .leading)
            .foregroundColor(.black)
            .multilineTextAlignment(.leading)
    }
}
#Preview {
    IntroView(intro: """
Chào mọi người,Mình tên là Như Thảo, một học sinh đầy năng động và ham học hỏi.
Mình hiện đang theo học tại trường tiểu học Đào Sơn Tây.
""")
}
