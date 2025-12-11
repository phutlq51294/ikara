//
//  PerformEnum.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 3/12/25.
//

enum PerformDialog {
    case exit
    case restart
    case hidden
    
    var title: String {
        switch self {
        case .exit:
            return Lang.doYouWantToExit.localizedString
        case .restart:
            return Lang.doYouWantToRestart.localizedString
        case .hidden:
            return ""
        }
    }
}
