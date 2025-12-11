//
//  PracticeView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct ScrollableScrollView<Content: View>: UIViewRepresentable {
    @Binding var scrollOffset: CGFloat
    let content: () -> Content

    func makeCoordinator() -> Coordinator {
        Coordinator(scrollOffset: $scrollOffset)
    }

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = .clear
        scrollView.isScrollEnabled = false // Khóa kéo thả

        let hosting = UIHostingController(rootView: content())
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        hosting.view.backgroundColor = .clear

        scrollView.addSubview(hosting.view)

        NSLayoutConstraint.activate([
            hosting.view.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            hosting.view.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            hosting.view.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        ])

        scrollView.delegate = context.coordinator
        context.coordinator.hostingController = hosting
        context.coordinator.scrollView = scrollView

        return scrollView
    }

    func updateUIView(_ uiView: UIScrollView, context: Context) {
        context.coordinator.hostingController.rootView = content()
        
        // Đảm bảo scroll luôn bị khóa
        uiView.isScrollEnabled = false

        // Đảm bảo layout xong thì mới set offset
        uiView.layoutIfNeeded()

        context.coordinator.updateScrollPosition(to: scrollOffset)
    }

    class Coordinator: NSObject, UIScrollViewDelegate {
        var scrollOffset: Binding<CGFloat>
        var hostingController: UIHostingController<Content>!
        weak var scrollView: UIScrollView?
        var isUpdatingFromBinding = false

        init(scrollOffset: Binding<CGFloat>) {
            self.scrollOffset = scrollOffset
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            guard !isUpdatingFromBinding else { return }
            scrollOffset.wrappedValue = scrollView.contentOffset.x
        }

        func updateScrollPosition(to offset: CGFloat) {
            guard let scrollView = scrollView else { return }
            guard scrollView.contentSize.width > 0 else { return }

            let maxOffset = max(0, scrollView.contentSize.width - scrollView.bounds.width)
            let clamped = min(max(0, offset), maxOffset)

            guard abs(scrollView.contentOffset.x - clamped) > 0.5 else { return }

            isUpdatingFromBinding = true
            scrollView.contentOffset = CGPoint(x: clamped, y: 0)
            DispatchQueue.main.async { [weak self] in
                self?.isUpdatingFromBinding = false
            }
        }
    }
}

struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

// MARK: - Rest View
struct RestView: View {
    let index: Int
    
    var body: some View {
        ZStack(alignment: .center) {
            Img.icRelax.image
                .resizable()
                .scaledToFit()
                .frame(width: 18.w, height: 64.w)
                .foregroundColor(.white)
        }
        .frame(width: beatWidth, height: beatHeight)
    }
}

// MARK: - Beat View
struct BeatView: View {
    let index: Int
    
    var body: some View {
        ZStack(alignment: .center) {
            RoundedRectangle(cornerRadius: 4)
                .fill(ColorDefine.D9D9D9.color)
                .frame(width: 14.w, height: 64.w)
        }
        .frame(width: beatWidth, height: beatHeight)
    }
}

// MARK: - User Beat View (màu xanh)
struct UserBeatView: View {
    var body: some View {
        ZStack(alignment: .center) {
            RoundedRectangle(cornerRadius: 4)
                .fill(ColorDefine.blue19A4FA.color)
                .frame(width: 14.w, height: 64.w)
        }
        .frame(width: beatWidth, height: beatHeight)
    }
}

struct BeatAnimationView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = BeatAnimContainer()
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard let view = uiView as? BeatAnimContainer else { return }
        view.startAnimation()
    }
}

final class BeatAnimContainer: UIView {

    private let shape = CAShapeLayer()
    private var didSetupLayer = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .clear
        let color = ColorDefine.blue19A4FA.uiColor
        shape.fillColor = color.cgColor
        layer.addSublayer(shape)
        isUserInteractionEnabled = false
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // cập nhật đúng kích thước layer khi SwiftUI đã set frame
        shape.frame = bounds

        shape.path = UIBezierPath(
            roundedRect: bounds,
            cornerRadius: 5
        ).cgPath

        if !didSetupLayer {
            didSetupLayer = true
            startAnimation()
        }
    }

    func startAnimation() {
        guard bounds.width > 0, bounds.height > 0 else { return }

        shape.removeAllAnimations()

        shape.opacity = 1.0
        shape.transform = CATransform3DMakeScale(0.25, 0.8, 1)

        let scale = CABasicAnimation(keyPath: "transform")
        scale.fromValue = CATransform3DMakeScale(0.25, 0.8, 1)
        scale.toValue = CATransform3DMakeScale(1, 1, 1)

        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 1
        fade.toValue = 0

        let group = CAAnimationGroup()
        group.animations = [scale, fade]
        group.duration = 0.40
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        group.isRemovedOnCompletion = false
        group.fillMode = .forwards

        shape.add(group, forKey: "beatAnim")
    }
}

// MARK: - Top Rounded Rectangle Shape
struct TopRoundedRectangle: Shape {
    var cornerRadius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(cornerRadius, rect.width / 2, rect.height / 2)
        
        // Start from top left (after corner)
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        
        // Top left corner
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + radius, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.minY)
        )
        
        // Top edge
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        
        // Top right corner
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + radius),
            control: CGPoint(x: rect.maxX, y: rect.minY)
        )
        
        // Right edge
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        
        // Bottom edge
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        
        // Left edge (back to start)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        
        return path
    }
}
