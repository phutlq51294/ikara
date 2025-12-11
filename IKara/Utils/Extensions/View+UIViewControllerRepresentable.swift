//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation
import SwiftUI
import UIKit

struct ModalView<T: View>: UIViewControllerRepresentable {
    let view: T
    let isModal: Bool
    let onDismissalAttempt: (() -> Void)?

    /// Make UI ViewController
    /// - Parameter context: Context
    /// - Returns: UIHostingController
    func makeUIViewController(context: Context) -> UIHostingController<T> {
        UIHostingController(rootView: view)
    }

    /// update UI ViewController
    /// - Parameters:
    ///   - uiViewController: UIHostingController
    ///   - context: Context
    func updateUIViewController(_ uiViewController: UIHostingController<T>, context: Context) {
        context.coordinator.modalView = self
        uiViewController.rootView = view
        uiViewController.parent?.presentationController?.delegate = context.coordinator
    }

    /// Make Coordinator
    /// - Returns: Coordinator
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIAdaptivePresentationControllerDelegate {
        var modalView: ModalView

        init(_ modalView: ModalView) {
            self.modalView = modalView
        }

        /// Presentation Controller Should Dismiss
        /// - Parameter presentationController: UIPresentationController
        /// - Returns: Bool
        func presentationControllerShouldDismiss(_ presentationController: UIPresentationController) -> Bool {
            !modalView.isModal
        }

        /// Presentation Controller Did Attempt To Dismiss
        /// - Parameter presentationController: UIPresentationController
        func presentationControllerDidAttemptToDismiss(_ presentationController: UIPresentationController) {
            modalView.onDismissalAttempt?()
        }
    }
}

extension View {
    /// presentation
    /// - Parameters:
    ///   - isModal: Bool
    ///   - onDismissalAttempt: (() -> Void)? = nil)
    /// - Returns: View
    func presentation(isModal: Bool, onDismissalAttempt: (() -> Void)? = nil) -> some View {
        ModalView(view: self, isModal: isModal, onDismissalAttempt: onDismissalAttempt)
    }
}
