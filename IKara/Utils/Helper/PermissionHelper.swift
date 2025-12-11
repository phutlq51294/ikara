//
//  PermissionHelper.swift
//  IKara
//
//  Created by Phien on 24/11/25.
//

import UIKit
import AVFoundation
import Photos

enum PermissionHelper {
    
    static func checkCameraPermission(completion: @escaping ValueCallback<Bool>) {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch status {
        case .authorized:
            completion(true)
            
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
            
        case .denied, .restricted:
            completion(false)
            
        @unknown default:
            completion(false)
        }
    }
    
    static func openAppSettings() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
            return
        }
        
        if UIApplication.shared.canOpenURL(settingsUrl) {
            UIApplication.shared.open(settingsUrl)
        }
    }
    
    // Show Permission Alert
    
    static func showPermissionDeniedAlert(
        for permissionType: PermissionType,
        on viewController: UIViewController?
    ) {
        guard let viewController = viewController else { return }
        
        let title: String
        let message: String
        
        switch permissionType {
        case .camera:
            title = "Quyền truy cập máy ảnh bị từ chối"
            message = "Vui lòng cho phép truy cập máy ảnh trong Cài đặt để chụp ảnh đại diện."
        }
        
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Hủy", style: .cancel))
        
        alert.addAction(UIAlertAction(title: "Mở Cài đặt", style: .default) { _ in
            openAppSettings()
        })
        
        viewController.present(alert, animated: true)
    }
    
    enum PermissionType {
        case camera
    }
}
