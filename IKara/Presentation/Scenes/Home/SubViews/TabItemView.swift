//
//  TabItemView.swift
//  IKara
//
//  Created by Hoang Minh Tien on 11/1/25.
//

import SwiftUI

struct TabItemView: View {
    @ObservedObject var homeViewModel: HomeViewModel
    let tabItem: TabItem
    @State private var isPressed = false

    var body: some View {
        VStack(spacing: 2.w) {
            ZStack {
                // Glow effect cho selected tab trong modern UI
                if homeViewModel.useModernUI && homeViewModel.selectedTab == tabItem {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [ModernColors.neonBlue.opacity(0.4), .clear],
                                center: .center,
                                startRadius: 5,
                                endRadius: 20
                            )
                        )
                        .frame(width: 40.w, height: 40.w)
                        .blur(radius: 8)
                }
                
                tabItem.image(isSelected: homeViewModel.selectedTab == tabItem)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26.w, height: 26.w)
                    .frame(alignment: .center)
                    .shadow(
                        color: (homeViewModel.useModernUI && homeViewModel.selectedTab == tabItem) ? ModernColors.neonBlue.opacity(0.5) : .clear,
                        radius: (homeViewModel.useModernUI && homeViewModel.selectedTab == tabItem) ? 8 : 0
                    )
            }
            
            Text(tabItem.title)
                .font(.roboto(homeViewModel.selectedTab == tabItem ? .bold : .regular, size: 14.w))
                .kerning(-0.24)
                .foregroundColor(
                    homeViewModel.useModernUI ?
                        (homeViewModel.selectedTab == tabItem ? ModernColors.neonBlue : Color.gray.opacity(0.6)) :
                        (homeViewModel.selectedTab == tabItem ? Color.blue19A4FA : Color.gray9D9D9D)
                )
                .frame(height: 20.w, alignment: .center)
                .lineLimit(1)
                .truncationMode(.tail)
                .multilineTextAlignment(.center)
        }
        .frame(width: ScreenUtils.width / 5, height: 48.w, alignment: .center)
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .animation(.easeInOut(duration: 0.3), value: homeViewModel.selectedTab)
        .onTapGesture {
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                homeViewModel.selectedTab = tabItem
            }
        }
    }
}

#Preview {
    TabItemView(homeViewModel: HomeViewModel(), tabItem: TabItem.lesson)
}
