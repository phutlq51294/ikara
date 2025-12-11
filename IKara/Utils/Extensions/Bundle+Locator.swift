//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

class BundleLocator {}
extension Bundle {
    static let resourceBundleName = "ArchitectureBundle"
    static var Module: Bundle {
        let myBundle = Bundle(for: BundleLocator.self)

        guard
            let resourceBundleURL = myBundle.url(
                forResource: resourceBundleName,
                withExtension: "bundle"
            )
        else {
            fatalError("\(resourceBundleName).bundle not found!")
        }

        guard let resourceBundle = Bundle(url: resourceBundleURL)
        else {
            fatalError("Cannot access \(resourceBundleName).bundle!")
        }

        return resourceBundle
    }

    /// Get Localized String
    /// - Parameter key: String
    /// - Returns: String
    func localizedString(forKey key: String) -> String {
        self.localizedString(forKey: key, value: nil, table: nil)
    }
}
