//
//  HitInfoUIView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 26/11/25.
//

import SwiftUI

class HitInfoUIView: UIView {
    private let hitLayer = CALayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.addSublayer(hitLayer)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func update(
        positions: [Position],
        pixelsPerSecond: CGFloat,
        height: CGFloat,
        totalDuration: TimeInterval
    ) {
        hitLayer.frame = CGRect(
            x: 0,
            y: 0,
            width: CGFloat(totalDuration) * pixelsPerSecond,
            height: height
        )
        hitLayer.sublayers?.removeAll() // xoá path cũ để tránh leak
        
        for pos in positions {
            let startX = CGFloat(pos.start) * pixelsPerSecond
            let width = CGFloat(pos.end - pos.start) * pixelsPerSecond
            guard width > 0 else { continue }
            
            let layer = CALayer()
            layer.backgroundColor = UIColor.green.cgColor
            layer.frame = CGRect(x: startX, y: 0, width: width, height: height)
            layer.cornerRadius = height / 2
            hitLayer.addSublayer(layer)
        }
    }
}

// MARK: - HIT INFO UIView REPRESENTABLE
struct HitInfoUIViewRepresentable: UIViewRepresentable {
    let positions: [Position]
    let pixelsPerSecond: CGFloat
    let height: CGFloat
    let totalDuration: TimeInterval
    
    func makeUIView(context: Context) -> HitInfoUIView {
        let view = HitInfoUIView()
        return view
    }
    
    func updateUIView(_ uiView: HitInfoUIView, context: Context) {
        uiView.update(
            positions: positions,
            pixelsPerSecond: pixelsPerSecond,
            height: height,
            totalDuration: totalDuration
        )
    }
}
