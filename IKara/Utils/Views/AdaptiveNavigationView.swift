//
//  AdaptiveNavigationView.swift
//  IKara
//
//  Created by admin on 13/11/25.
//

import SwiftUI

struct NavigationContainer<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        NavigationView {
            content()
                .navigationTitleCompat("")
                .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
    }
}
