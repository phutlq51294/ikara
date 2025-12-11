//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import SwiftUI

struct PreviewIPhone13ProMaxLandscapeModifier: ViewModifier {
    /// Body
    /// - Parameter content: Content
    /// - Returns: View
    func body(content: Content) -> some View {
        content
            .previewLayout(.fixed(width: 926, height: 428))
            .environment(\.horizontalSizeClass, .compact)
            .environment(\.verticalSizeClass, .compact)
    }
}

struct PreviewIPhone12MiniLandscapeModifier: ViewModifier {
    /// Body
    /// - Parameter content: Content
    /// - Returns: View
    func body(content: Content) -> some View {
        content
            .previewLayout(.fixed(width: 812, height: 375))
            .environment(\.horizontalSizeClass, .compact)
            .environment(\.verticalSizeClass, .compact)
    }
}

struct PreviewIPhoneSELandscapeModifier: ViewModifier {
    /// Body
    /// - Parameter content: Content
    /// - Returns: View
    func body(content: Content) -> some View {
        content
            .previewLayout(.fixed(width: 667, height: 375))
            .environment(\.horizontalSizeClass, .compact)
            .environment(\.verticalSizeClass, .compact)
    }
}

struct PreviewIPhoneLandscapeModifier: ViewModifier {
    /// Body
    /// - Parameter content: Content
    /// - Returns: View
    func body(content: Content) -> some View {
        content
            .previewLayout(.fixed(width: 568, height: 320))
            .environment(\.horizontalSizeClass, .compact)
            .environment(\.verticalSizeClass, .compact)
    }
}

extension View {
    func previewIPhone13ProMaxLandscape() -> some View {
        self.modifier(PreviewIPhone13ProMaxLandscapeModifier())
    }

    func previewIPhoneSE2Landscape() -> some View {
        self.modifier(PreviewIPhoneSELandscapeModifier())
    }

    func previewIPhoneSELandscape() -> some View {
        self.modifier(PreviewIPhoneLandscapeModifier())
    }

    func previewIPhone12MiniLandscape() -> some View {
        self.modifier(PreviewIPhone12MiniLandscapeModifier())
    }

    /// Make cornerRadius
    /// - Parameters:
    ///   - radius: CGFloat
    ///   - corners: UIRectCorner
    /// - Returns: View with corner
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners) )
    }
}

// MARK: - RoundedCorner
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    /// path
    /// - Parameter content: CGRect
    /// - Returns: View
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
