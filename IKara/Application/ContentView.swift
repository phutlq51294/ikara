//
//  ContentView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var app: Application
    
    init(app: Application) {
        self.app = app
    }
    
    var body: some View {
        VStack {
            switch app.page {
            case .splash:
                SplashView()
            case .login:
                LoginView()
                    .environmentObject(app)
            case .onboarding:
                OnboardingView()
                    .environmentObject(app)
            case .home:
                HomeView()
                    .environmentObject(app)
            }
        }
        .onAppear {
            UITabBar.appearance().isHidden = true
            app.initializeIfNeeded()
        }
    }
}

#Preview {
    ContentView(app: .init())
}
