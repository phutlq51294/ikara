//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import UIKit

@available(iOS 14.0, *)
extension UIControl {
    /// Add Action
    /// - Parameters:
    ///   - controlEvents: UIControl.Event
    ///   - closure: () -> Void
    func addAction(
        for controlEvents: UIControl.Event = .touchUpInside, _ closure: @escaping () -> Void
    ) {
        addAction(UIAction { (_ action: UIAction) in closure() }, for: controlEvents)
    }
}

extension Collection {
    /// Returns the element at the specified index
    /// - Parameters:
    ///   - index: Index
    /// - Returns: Element
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
