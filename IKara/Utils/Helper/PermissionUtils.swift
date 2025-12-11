//
//  PermissionUtils.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 4/12/25.
//

import Foundation
import AVFAudio
import AVFoundation
import UIKit
import AudioKit

enum PermissionUtils {
    static func checkRecordPermission(message: String, completion: @escaping (Bool) -> Void) {
        let isUndetermined = AVAudioSession.sharedInstance().recordPermission == .undetermined
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                if granted {
                    completion(true)
                } else if isUndetermined {
                    completion(false)
                } else {
                    self.showPermissionPopup(
                        title: Lang.requestAccessMic.localizedString,
                        message: message,
                        completion: completion
                    )
                }
            }
        }
    }
    
    static func showPermissionPopup(title: String, message: String, completion: @escaping (Bool) -> Void) {
        let rootViewController = ScreenUtils.getTopViewController()
        let titleAlert = String(format: title, ConfigKey.productName.value)
        let alert = UIAlertController(
            title: titleAlert,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(
            title: Lang.decline.localizedString,
            style: .cancel,
            handler: { _ in
                completion(false)
            }
        ))
        
        alert.addAction(UIAlertAction(title: Localization.agree.localizedString, style: .default) { _ in
            if let appSettingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(appSettingsURL, options: [:], completionHandler: { _ in
                    // Ngăn không cho dismiss Alert khi nhấn đồng ý
                    DispatchQueue.main.async {
                        rootViewController?.present(alert, animated: true, completion: nil)
                    }
                })
            }
        })
        
        rootViewController?.present(alert, animated: true, completion: nil)
    }
    
    static func initPermision() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            Settings.sampleRate = audioSession.sampleRate
            Settings.channelCount = 2
            Settings.audioFormat = AVAudioFormat(
                standardFormatWithSampleRate: audioSession.sampleRate,
                channels: 2
            ) ?? AVAudioFormat()
            Settings.recordingBufferLength = .shortest
            Settings.fixTruncatedRecordings = true
            try AVAudioSession.sharedInstance().setCategory(
                .playAndRecord,
                mode: .default,
                options: [.defaultToSpeaker, .allowBluetoothA2DP, .mixWithOthers]
            )
            try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
            try (AVAudioSession.sharedInstance()).setActive(true)
        } catch {
            Logger.error(message: "[Record] configureRecordingAndPlaybackOptions error")
        }
    }
}
