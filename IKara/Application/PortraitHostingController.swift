//
//  PortraitHostingController.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI
import UIKit

class PortraitHostingController<Content: View>: UIHostingController<Content> {

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if OrientationManager.shared.forceLandscape {
            return [.landscapeLeft, .landscapeRight]
        } else {
            return .portrait
        }
    }

    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        if OrientationManager.shared.forceLandscape {
            return .landscapeLeft
        } else {
            return .portrait
        }
    }

    override var shouldAutorotate: Bool { true }
}

class OrientationManager {
    static let shared = OrientationManager()
    private init() {}

    // true = landscape, false = portrait
    var forceLandscape: Bool = false {
        didSet {
            UIApplication.shared.isIdleTimerDisabled = forceLandscape
        }
    }
}
