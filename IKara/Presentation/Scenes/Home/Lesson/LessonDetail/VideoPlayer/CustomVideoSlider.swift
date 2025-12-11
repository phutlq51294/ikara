//
//  CustomVideoSlider.swift
//  IKara
//
//  Created on 9/7/25.
//

import SwiftUI
import UIKit

class CustomTrackSlider: UISlider {
    private let horizontalHitPadding: CGFloat = 30.h
    private let verticalHitPadding: CGFloat = 30.h
    
    override func trackRect(forBounds bounds: CGRect) -> CGRect {
        let padding: CGFloat = 5.w
        let trackHeight: CGFloat = 3.h
        let width = bounds.width - (padding * 2)
        let originY = (bounds.height - trackHeight) / 2
        return CGRect(
            x: padding,
            y: originY,
            width: max(width, 0),
            height: trackHeight
        )
    }
    
    override var intrinsicContentSize: CGSize {
        var size = super.intrinsicContentSize
        size.height += verticalHitPadding * 2
        return size
    }
    
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        var fittedSize = super.sizeThatFits(size)
        fittedSize.height = max(fittedSize.height, intrinsicContentSize.height)
        return fittedSize
    }
    
    // Tăng vùng touch area để dễ kéo hơn
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // Mở rộng vùng touch area: tăng 50pt mỗi bên theo cả 2 chiều
        // Giá trị âm càng nhỏ (ví dụ -50) thì vùng touch area càng lớn
        let expandedBounds = bounds.insetBy(dx: -horizontalHitPadding, dy: -verticalHitPadding)
        if expandedBounds.contains(point) {
            return super.hitTest(point, with: event)
        }
        return nil
    }
    
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        // Cho phép bắt touch ngay cả khi người dùng chạm ngoài bounds gốc
        let expandedBounds = bounds.insetBy(dx: -horizontalHitPadding, dy: -verticalHitPadding)
        return expandedBounds.contains(point)
    }
}

struct CustomVideoSlider: UIViewRepresentable {
    @Binding var value: Double
    var range: ClosedRange<Double>
    var onValueChanged: ((Double) -> Void)?
    var onSeekStart: (() -> Void)?
    var onSeekChanged: ((Double) -> Void)?
    var onSeekEnd: ((Double) -> Void)?
    
    func makeUIView(context: Context) -> UISlider {
        let slider = CustomTrackSlider()
        slider.minimumValue = Float(range.lowerBound)
        slider.maximumValue = Float(range.upperBound)
        slider.value = Float(value)
        
        // Màu xanh cho thumb và track đã xem
        let blueColor = ColorDefine.blue19A4FA.uiColor
        let grayColor = ColorDefine.grayD8D7D7.uiColor
        
        slider.tintColor = blueColor
        slider.thumbTintColor = blueColor
        
        // Set minimumTrackTintColor để đảm bảo màu xanh trên iOS dưới 16
        slider.minimumTrackTintColor = blueColor
        slider.maximumTrackTintColor = grayColor
        
        // Track với 2 đầu vuông (không bo tròn)
        slider.setMinimumTrackImage(createTrackImage(color: blueColor), for: .normal)
        slider.setMaximumTrackImage(createTrackImage(color: grayColor), for: .normal)
        
        // Thumb bình thường: 10x10
        slider.setThumbImage(createThumbImage(size: 10.w), for: .normal)
        // Thumb khi đang kéo: 16x16
        slider.setThumbImage(createThumbImage(size: 16.w), for: .highlighted)
        
        // Add targets for different events
        slider.addTarget(
            context.coordinator,
            action: #selector(Coordinator.valueChanged(_:)),
            for: .valueChanged
        )
        slider.addTarget(
            context.coordinator,
            action: #selector(Coordinator.sliderTouchDown(_:)),
            for: .touchDown
        )
        slider.addTarget(
            context.coordinator,
            action: #selector(Coordinator.sliderTouchUp(_:)),
            for: [.touchUpInside, .touchUpOutside]
        )
        
        context.coordinator.slider = slider
        context.coordinator.parent = self
        
        return slider
    }
    
    func updateUIView(_ uiView: UISlider, context: Context) {
        // Update range nếu thay đổi
        let minValue = Float(max(range.lowerBound, 0))
        let maxValue = Float(max(range.upperBound, 0.1))
        
        if abs(uiView.minimumValue - minValue) > 0.001 {
            uiView.minimumValue = minValue
        }
        if abs(uiView.maximumValue - maxValue) > 0.001 {
            uiView.maximumValue = maxValue
        }
        
        // Chỉ update value nếu không đang drag và giá trị khác biệt
        if !context.coordinator.isDragging {
            // Đảm bảo value nằm trong range
            let clampedValue = min(max(value, range.lowerBound), range.upperBound)
            let sliderValue = Double(uiView.value)
            let diff = abs(sliderValue - clampedValue)
            // Update nếu khác biệt >= 0.2 giây để responsive hơn
            if diff >= 0.2 {
                uiView.value = Float(clampedValue)
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func createThumbImage(size: CGFloat) -> UIImage? {
        let blueColor = ColorDefine.blue19A4FA.uiColor
        
        if #available(iOS 10.0, *) {
            let imageSize = CGSize(width: size, height: size)
            let renderer = UIGraphicsImageRenderer(size: imageSize)
            return renderer.image { context in
                blueColor.setFill()
                context.cgContext.fillEllipse(in: CGRect(origin: .zero, size: imageSize))
            }
        } else {
            // Fallback cho iOS < 10
            let imageSize = CGSize(width: size, height: size)
            UIGraphicsBeginImageContextWithOptions(imageSize, false, 0)
            defer { UIGraphicsEndImageContext() }
            
            guard let context = UIGraphicsGetCurrentContext() else { return nil }
            context.setFillColor(blueColor.cgColor)
            context.fillEllipse(in: CGRect(x: 0, y: 0, width: imageSize.width, height: imageSize.height))
            
            return UIGraphicsGetImageFromCurrentImageContext()
        }
    }
    
    func createTrackImage(color: UIColor) -> UIImage? {
        let trackHeight: CGFloat = 3.h // Chiều cao track
        let trackWidth: CGFloat = 1 // Chiều rộng tối thiểu, sẽ được stretch
        
        if #available(iOS 10.0, *) {
            let imageSize = CGSize(width: trackWidth, height: trackHeight)
            let renderer = UIGraphicsImageRenderer(size: imageSize)
            return renderer.image { context in
                color.setFill()
                // Vẽ hình chữ nhật với 2 đầu vuông (không bo tròn)
                context.cgContext.fill(CGRect(origin: .zero, size: imageSize))
            }.resizableImage(withCapInsets: .zero, resizingMode: .stretch)
        } else {
            // Fallback cho iOS < 10
            let imageSize = CGSize(width: trackWidth, height: trackHeight)
            UIGraphicsBeginImageContextWithOptions(imageSize, false, 0)
            defer { UIGraphicsEndImageContext() }
            
            guard let context = UIGraphicsGetCurrentContext() else { return nil }
            context.setFillColor(color.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: imageSize.width, height: imageSize.height))
            
            let image = UIGraphicsGetImageFromCurrentImageContext()
            return image?.resizableImage(withCapInsets: .zero, resizingMode: .stretch)
        }
    }
    
    class Coordinator: NSObject {
        var parent: CustomVideoSlider?
        var slider: UISlider?
        var isDragging = false
        
        @objc
        func sliderTouchDown(_ sender: UISlider) {
            isDragging = true
            // Set thumb lớn hơn khi bắt đầu kéo
            sender.setThumbImage(parent?.createThumbImage(size: 16.w), for: .normal)
            if let parent = parent {
                parent.onSeekStart?()
            }
        }
        
        @objc
        func sliderTouchUp(_ sender: UISlider) {
            isDragging = false
            // Set thumb nhỏ lại khi thả tay
            sender.setThumbImage(parent?.createThumbImage(size: 10.w), for: .normal)
            // Update value when drag ends - đảm bảo giá trị chính xác
            if let parent = parent {
                // Lấy giá trị chính xác từ slider
                let newValue = Double(sender.value)
                // Clamp giá trị trong range để đảm bảo chính xác
                let clampedValue = min(max(newValue, Double(sender.minimumValue)), Double(sender.maximumValue))
                // Set giá trị chính xác vào slider trước khi callback
                sender.value = Float(clampedValue)
                parent.value = clampedValue
                parent.onSeekEnd?(clampedValue)
                parent.onValueChanged?(clampedValue)
            }
        }
        
        @objc
        func valueChanged(_ sender: UISlider) {
            // Update binding during drag for smooth UI update
            // Nhưng không trigger seek ngay, chỉ khi thả tay
            if let parent = parent {
                let newValue = Double(sender.value)
                // Chỉ update UI binding, không call onValueChanged
                parent.value = newValue
                parent.onSeekChanged?(newValue)
            }
        }
    }
}
