//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import UIKit

class UIDeviceExtension {}

enum Model: String {
    case simulator = "simulator/sandbox"
    case iPhone6S = "iPhone 6S"
    case iPhone6SPlus = "iPhone 6S Plus"
    case iPhoneSE = "iPhone SE"
    case iPhone7 = "iPhone 7"
    case iPhone7Plus = "iPhone 7 Plus"
    case iPhone8 = "iPhone 8"
    case iPhone8Plus = "iPhone 8 Plus"
    case iPhoneX = "iPhone X"
    case iPhoneXS = "iPhone XS"
    case iPhoneXSMax = "iPhone XS Max"
    case iPhoneXR = "iPhone XR"
    case iPhone11 = "iPhone 11"
    case iPhone11Pro = "iPhone 11 Pro"
    case iPhone11ProMax = "iPhone 11 Pro Max"
    case iPhoneSE2 = "iPhone SE 2nd gen"
    case iPhone12mini = "iPhone 12 mini"
    case iPhone12 = "iPhone 12"
    case iPhone12Pro = "iPhone 12 Pro"
    case iPhone12ProMax = "iPhone 12 Pro Max"
    case iPhone13Mini = "iPhone 13 mini"
    case iPhone13 = "iPhone 13"
    case iPhone13Pro = "iPhone 13 Pro"
    case iPhone13ProMax = "iPhone 13 Pro Max"
    case iPhoneSE3 = "iPhone SE (3rd generation)"
    case unrecognized = "?unrecognized?"
}

extension UIDevice {
    var type: Model {
        var systemInfo = utsname()
        uname(&systemInfo)
        let modelCode = withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { ptr in
                String(validatingUTF8: ptr)
            }
        }
        let modelMap: [String: Model] = [
            "i386": .simulator, // Simulator
            "x86_64": .simulator,
            "iPhone8,1": .iPhone6S, // iPhone
            "iPhone8,2": .iPhone6SPlus,
            "iPhone8,4": .iPhoneSE,
            "iPhone9,1": .iPhone7,
            "iPhone9,3": .iPhone7,
            "iPhone9,2": .iPhone7Plus,
            "iPhone9,4": .iPhone7Plus,
            "iPhone10,1": .iPhone8,
            "iPhone10,4": .iPhone8,
            "iPhone10,2": .iPhone8Plus,
            "iPhone10,5": .iPhone8Plus,
            "iPhone10,3": .iPhoneX,
            "iPhone10,6": .iPhoneX,
            "iPhone11,2": .iPhoneXS,
            "iPhone11,4": .iPhoneXSMax,
            "iPhone11,6": .iPhoneXSMax,
            "iPhone11,8": .iPhoneXR,
            "iPhone12,1": .iPhone11,
            "iPhone12,3": .iPhone11Pro,
            "iPhone12,5": .iPhone11ProMax,
            "iPhone12,8": .iPhoneSE2,
            "iPhone13,1": .iPhone12mini,
            "iPhone13,2": .iPhone12,
            "iPhone13,3": .iPhone12Pro,
            "iPhone13,4": .iPhone12ProMax,
            "iPhone14,4": .iPhone13Mini,
            "iPhone14,5": .iPhone13,
            "iPhone14,2": .iPhone13Pro,
            "iPhone14,3": .iPhone13ProMax,
            "iPhone14,6": .iPhoneSE3
        ]

        if let model = modelMap[String(validatingUTF8: modelCode ?? .empty) ?? .empty] {
            if model == .simulator {
                if let simModelCode = ProcessInfo().environment["SIMULATOR_MODEL_IDENTIFIER"] {
                    if let simModel = modelMap[String(validatingUTF8: simModelCode) ?? ""] {
                        return simModel
                    }
                }
            }
            return model
        }
        return Model.unrecognized
    }

    /// Returns `true` if the device has a notch
    static var hasNotch: Bool {
        guard #available(iOS 11.0, *),
        let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow })
        else { return false }
        if UIDevice.current.orientation.isPortrait {
            return window.safeAreaInsets.top >= 44
        } else {
            return window.safeAreaInsets.left > 0 || window.safeAreaInsets.right > 0
        }
    }

    static let landscapesOrientation: [UIDeviceOrientation] = [
        UIDeviceOrientation.landscapeLeft,
        UIDeviceOrientation.landscapeRight
    ]

    static var isLandspace: Bool {
        UIDevice.current.orientation == .landscapeLeft || UIDevice.current.orientation == .landscapeRight
    }
    
    static let modelName: String = {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        
        return identifier
    }()
    
    private static func parseDeviceIdentifier(_ identifier: String) -> (String, Int, Int) {
        let components = identifier.split(separator: ",")
        guard components.count == 2,
              let versionMajor = Int(components[0].drop { $0.isLetter }),
              let versionMinor = Int(components[1])
        else {
            return ("Unknown", 0, 0)
        }
        let deviceType = String(components[0].prefix { $0.isLetter })
        return (deviceType, versionMajor, versionMinor)
    }
    
    static let isOlderIphone8: Bool = {
        let (deviceType, versionMajor, _) = parseDeviceIdentifier(modelName)
        return deviceType == "iPhone" && versionMajor < 10
    }()
}
