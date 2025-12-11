//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import SwiftUI

extension UIApplication {
    /// Close Keyboard
    func closeKeyboard() {
        sendAction(
            #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
        )
    }

    /// Out Focus
    func outFocus() {
        sendAction(
            #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
        )
    }
}
