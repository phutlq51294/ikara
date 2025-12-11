//
//  AppEnum.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

enum Page {
    case splash
    case login
    case onboarding
    case home
}

enum TabItem: Int, CaseIterable, Equatable {
    case lesson
    case pratice
    case perform
    case breath
    case rhythm
    
    var title: String {
        switch self {
        case .lesson:
            Localization.lesson.localizedString
        case .pratice:
            Localization.practiceSinging.localizedString
        case .breath:
            Localization.breath.localizedString
        case .rhythm:
            Localization.rhythm.localizedString
        case .perform:
            Localization.perform.localizedString
        }
    }
  
    func image(isSelected: Bool) -> Image {
        switch self {
        case .lesson:
            return isSelected ? Img.icLessonSelected.image : Img.icLesson.image
        case .pratice:
            return isSelected ? Img.icPerformSelected.image : Img.icPerform.image
        case .breath:
            return isSelected ? Img.icBreathSelected.image : Img.icBreath.image
        case .rhythm:
            return isSelected ? Img.icRhythmSelected.image : Img.icRhythm.image
        case .perform:
            return isSelected ? Img.icPracticeSelected.image : Img.icPractice.image
        }
    }
}

enum StatusApi {
    case OK
    case FAILED
    var status: String {
        switch self {
        case .OK:
            return "OK"
        case .FAILED:
            return "FAILED"
        }
    }
}

enum ExternalURLType {
    case MessengerApp
    case MessengerWeb
    var getURL: String {
        switch self {
        case .MessengerApp:
            return "fb-messenger://user-thread/337093136372372"
        case .MessengerWeb:
            return "https://m.me/337093136372372"
        }
    }
}

enum EventName {
    case screenView
    
    var name: String {
        switch self {
        case .screenView:
            return "screen_view"
        }
    }
}
