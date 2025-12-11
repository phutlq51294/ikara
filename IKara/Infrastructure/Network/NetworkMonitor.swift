//
//  NetworkMonitor.swift
//  IKara
//
//  Created by Phien on 25/11/25.
//

import Reachability

class NetworkMonitor {
    static let shared = NetworkMonitor()
    
    private let reachability = try? Reachability()
    private init() {}
    private var isShowingAlert = false
    
    func startMonitoring() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reachabilityChanged(_:)),
            name: .reachabilityChanged,
            object: reachability
        )
        
        do {
            try reachability?.startNotifier()
        } catch {
            Logger.debug(message: "Unable to start notifier")
        }
    }
    
    func stopMonitoring() {
        reachability?.stopNotifier()
        NotificationCenter.default.removeObserver(self, name: .reachabilityChanged, object: reachability)
    }
    
    @objc
    private func reachabilityChanged(_ note: Notification) {
        let reach = note.object as? Reachability
        
        switch reach?.connection {
        case .wifi:
            Logger.debug(message: "WiFi connected")
        case .cellular:
            Logger.debug(message: "Cellular connected")
            
        default:
            showNoInternetAlert()
            Logger.debug(message: "No Internet")
        }
    }
    
    private func showNoInternetAlert() {
        guard !isShowingAlert else { return }
        isShowingAlert = true
        AlertUtils.showAlert(
            title: Localization.noInternetConnection.localizedString,
            primaryButtonTitle: Localization.ok.localizedString,
            primaryButtonTextColor: ColorDefine.blue19A4FA.color,
            onPrimaryButtonTap: {[weak self] in
                self?.isShowingAlert = false
            }
        )
    }
}
