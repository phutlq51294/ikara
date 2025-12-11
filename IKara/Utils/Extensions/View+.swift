//
//  View+.swift
//  IKara
//
//  Created by admin on 18/11/25.
//

import SwiftUI

extension View {
    @ViewBuilder
    func navigationDestinationIfAvailable<Dest: View>(
        _ isPresented: Binding<Bool>,
        destination: @escaping () -> Dest
    ) -> some View {
        background(
            NavigationLink(
                destination: destination(),
                isActive: isPresented,
                label: { EmptyView() }
            )
        )
    }
}

extension View {
    @ViewBuilder
    func hiddenNavigationBar() -> some View {
        self.navigationBarHidden(true)
            .navigationTitleCompat("")
    }
}

extension View {
    @ViewBuilder
    func navigationTitleCompat(_ title: String) -> some View {
        self.navigationBarTitle(title)
    }
}
