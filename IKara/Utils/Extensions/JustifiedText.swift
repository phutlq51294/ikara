//
//  JustifiedText.swift
//  IKara
//
//  Created by MTDU on 4/7/25.
//
import UIKit
import SwiftUI

struct JustifiedText: UIViewRepresentable {
    let text: String
    let font: UIFont
    let characterSpacing: CGFloat
    let lineSpacing: CGFloat
    let textColor: UIColor
    
    init(
        text: String,
        font: UIFont,
        characterSpacing: CGFloat = 0,
        lineSpacing: CGFloat = 0,
        textColor: UIColor = .label
    ) {
        self.text = text
        self.font = font
        self.characterSpacing = characterSpacing
        self.lineSpacing = lineSpacing
        self.textColor = textColor
    }
    
    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.numberOfLines = 0 // Cho phép nhiều dòng
        label.textAlignment = .justified // Căn đều hai bên
        label.lineBreakMode = .byWordWrapping // Ngắt dòng theo từ
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal) // Đảm bảo không bị nén ngang
        
        // Tạo attributed string với các thuộc tính tùy chỉnh
        let attributedString = createAttributedString()
        label.attributedText = attributedString
        
        return label
    }
    
    func updateUIView(_ uiView: UILabel, context: Context) {
        let attributedString = createAttributedString()
        uiView.attributedText = attributedString
    }
    
    private func createAttributedString() -> NSAttributedString {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .justified
        paragraphStyle.lineSpacing = lineSpacing
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: textColor, // Màu chữ
            .kern: characterSpacing, // Khoảng cách giữa các ký tự
            .paragraphStyle: paragraphStyle
        ]
        
        return NSAttributedString(string: text, attributes: attributes)
    }
}
