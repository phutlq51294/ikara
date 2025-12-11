//
//  HomeViewModel.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    private var cancellables = Set<AnyCancellable>()
    @Published var showDialog = true
    @Published var selectedTab: TabItem = .lesson
    @Published var hideTabbar: Bool = false
    @Injected var homeUsecase: HomeUsecase
    @Published var shouldShowDialogWaitingReview = false
    @Published var shouldShowDialogVersion = false
    @Published var storeUrl : String?
    @Published var publishDate : String?
    @Published var showNewFeatures: Bool = false
    
    deinit {
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
    
    init() {
        homeUsecase.getSetting()
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .finished:
                    print("✅ getSetting finished")
                case .failure(let error):
                    print("❌ getSetting error:", error)
                }
            } receiveValue: { setting in
                print("📌 Setting nhận được:", setting)
                // 👉 Logic show dialog chờ bản mới
                // Nếu publish = false → bật popup
                let isPublished = setting.publishInfo?.isV1Published ?? false
                self.shouldShowDialogWaitingReview = isPublished
                print("🎯 shouldShowDialog =", self.shouldShowDialogWaitingReview)
                self.publishDate = setting.publishInfo?.date
                
                // 👉 Logic 2: Check version
                let serverVersion = setting.version?.currentVersion ?? ""
                let localVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
                
                print("📌 Server version =", serverVersion)
                print("📌 App version    =", localVersion)
                
                if serverVersion.isVersionGreater(than: localVersion) {
                    self.shouldShowDialogVersion = true
                    print("🚨 Có bản cập nhật mới → show dialog")
                } else {
                    self.shouldShowDialogVersion = false
                    print("✅ App đang ở phiên bản mới nhất")
                }
                
                self.storeUrl = setting.version?.storeUrl ?? ""
                
                self.showNewFeatures = setting.status
                print("🎯 showNewFeatures =", self.showNewFeatures)
            }
            .store(in: &cancellables)
    }
}


extension String {
    /// So sánh version dạng "1.2.3" — trả về true nếu self > other
    func isVersionGreater(than other: String) -> Bool {
        let v1 = self.split(separator: ".").compactMap { Int($0) }
        let v2 = other.split(separator: ".").compactMap { Int($0) }
        
        for i in 0..<max(v1.count, v2.count) {
            let a = i < v1.count ? v1[i] : 0
            let b = i < v2.count ? v2[i] : 0
            if a != b { return a > b }
        }
        return false
    }
}
