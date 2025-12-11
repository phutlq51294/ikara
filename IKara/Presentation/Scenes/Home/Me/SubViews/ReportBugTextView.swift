//
//  ReportBugTextView.swift
//  IKara
//
//  Created by Phien on 20/11/25.
//
import SwiftUI

struct ReportBugTextView: UIViewRepresentable {
    @Binding var text: String
    var onTextChanged: ValueCallback<String>?
    var hintText: String
    var maxLength: Int
    var textInset: UIEdgeInsets
    var font: UIFont
    var textColor: UIColor

    init(
        text: Binding<String>,
        hintText: String = "Nhập nội dung...",
        maxLength: Int = 200,
        textInset: UIEdgeInsets = .zero,
        font: UIFont = UIFont.roboto(.regular, size: 14),
        textColor: UIColor = UIColor.white.withAlphaComponent(0.72),
        onTextChanged: ((String) -> Void)? = nil
    ) {
        self._text = text
        self.hintText = hintText
        self.maxLength = maxLength
        self.textInset = textInset
        self.font = font
        self.textColor = textColor
        self.onTextChanged = onTextChanged
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.font = font
        textView.isScrollEnabled = true
        textView.isEditable = true
        textView.isUserInteractionEnabled = true
        textView.backgroundColor = .clear
        textView.textColor = .white
        textView.textContainer.lineFragmentPadding = 0
        textView.textContainerInset = textInset

        let placeholderLabel = UILabel()
        placeholderLabel.text = hintText
        placeholderLabel.font = font
        placeholderLabel.textColor = textColor
        placeholderLabel.numberOfLines = 0
        placeholderLabel.tag = 999
        textView.addSubview(placeholderLabel)

        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            placeholderLabel.topAnchor.constraint(equalTo: textView.topAnchor, constant: textInset.top),
            placeholderLabel.leadingAnchor.constraint(equalTo: textView.leadingAnchor, constant: textInset.left),
            placeholderLabel.trailingAnchor.constraint(equalTo: textView.trailingAnchor, constant: -textInset.right)
        ])

        placeholderLabel.isHidden = !text.isEmpty

        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }

        uiView.textContainerInset = textInset

        if let placeholderLabel = uiView.viewWithTag(999) as? UILabel {
            placeholderLabel.isHidden = !text.isEmpty
        }
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: ReportBugTextView

        init(_ parent: ReportBugTextView) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            let newValue = textView.text ?? ""

            var finalText = newValue
            if newValue.count > parent.maxLength {
                finalText = String(newValue.prefix(parent.maxLength))
                textView.text = finalText
            }

            parent.text = finalText
            parent.onTextChanged?(finalText)

            if let placeholderLabel = textView.viewWithTag(999) as? UILabel {
                placeholderLabel.isHidden = !finalText.isEmpty
            }
        }
    }
}
