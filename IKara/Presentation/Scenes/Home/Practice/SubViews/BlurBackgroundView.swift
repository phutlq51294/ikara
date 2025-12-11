//
//  BlurBackgroundView.swift
//  IKara
//
//  Created by Admin on 27/11/25.
//

import SwiftUI

struct BlurBackgroundView: UIViewRepresentable {
    let style: UIBlurEffect.Style

    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: style))
        return view
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}
