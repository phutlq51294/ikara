//
//  LyricsTableViewCell.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 3/12/25.
//

import UIKit

class LyricsTableViewCell: UITableViewCell {
    static let reuseIdentifier = "LyricsTableViewCell"
    private let lyricsView = LyricsLayerView()
    private var currentGroup: LyricsGroupInfo?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        lyricsView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(lyricsView)

        NSLayoutConstraint.activate([
            lyricsView.topAnchor.constraint(equalTo: contentView.topAnchor),
            lyricsView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            lyricsView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            lyricsView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        currentGroup = nil
        lyricsView.currentNotes = []
        lyricsView.currentTime = 0
    }

    func configure(with group: LyricsGroupInfo, currentTime: TimeInterval) {
        currentGroup = group
        apply(notes: group.notes, currentTime: currentTime)
    }

    func updateProgress(_ currentTime: TimeInterval) {
        guard let group = currentGroup else { return }
        // Chỉ update currentTime, không cần gọi lại apply nếu notes không đổi
        // Tăng threshold lên 0.05s để giảm số lần update
        if abs(lyricsView.currentTime - currentTime) >= 0.05 {
            lyricsView.update(notes: group.notes, currentTime: currentTime)
        }
    }

    private func apply(notes: [Note], currentTime: TimeInterval) {
        if lyricsView.bounds.width > 0 && lyricsView.bounds.height > 0 {
            lyricsView.update(notes: notes, currentTime: currentTime)
        } else {
            lyricsView.currentNotes = notes
            lyricsView.currentTime = currentTime
            lyricsView.setNeedsLayout()
        }
    }
}

class LyricsLayerView: UIView {
    // MARK: - Properties
    let textLayer1 = CALayer()
    let textLayer2 = CALayer()
    var currentNotes: [Note] = []
    var currentTime: TimeInterval = 0
    
    // MARK: - Cache
    private var cachedImage1: CGImage?
    private var cachedText: String = ""
    private var cachedSize: CGSize = .zero
    private var lastRenderedTime: TimeInterval = -1
    private var lastRenderedProgress: [CGFloat] = []
    private let updateThreshold: TimeInterval = 0.05
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var intrinsicContentSize: CGSize {
        return CGSize(width: bounds.width, height: bounds.height)
    }
    
    private func setupLayers() {
        backgroundColor = UIColor.clear
        
        // Cấu hình layer 1 (nền)
        textLayer1.contentsScale = UIScreen.main.scale
        textLayer1.contentsGravity = .center
        textLayer1.isHidden = false
        textLayer1.masksToBounds = false
        
        // Cấu hình layer 2 (đè)
        textLayer2.contentsScale = UIScreen.main.scale
        textLayer2.contentsGravity = .center
        textLayer2.isHidden = false
        textLayer2.masksToBounds = false
        
        layer.addSublayer(textLayer1)
        layer.addSublayer(textLayer2)
    }
    
    // MARK: - Text Rendering
    private func drawTextImage(notes: [Note], currentTime: TimeInterval, color: UIColor, size: CGSize) -> UIImage? {
        guard size.width > 0 && size.height > 0, !notes.isEmpty else { return nil }
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        
        let padding: CGFloat = 20
        let maxWidth = size.width - padding * 2
        
        return renderer.image { context in
            UIColor.clear.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            let lines = layoutWords(notes: notes, currentTime: currentTime, maxWidth: maxWidth)
            let yOffset = calculateVerticalOffset(lines: lines, containerHeight: size.height)
            
            drawLines(lines: lines, yOffset: yOffset, containerWidth: size.width, color: color, context: context)
        }
    }
    
    private func layoutWords(notes: [Note], currentTime: TimeInterval, maxWidth: CGFloat) -> [[WordLayout]] {
        let font = UIFont.roboto(.medium, size: 24)
        let lineHeight = font.lineHeight
        let spaceWidth = " ".size(withAttributes: [.font: font]).width
        
        var lines: [[WordLayout]] = []
        var currentLine: [WordLayout] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        
        for note in notes {
            guard let text = note.text, !text.isEmpty else { continue }
            
            let wordWidth = text.size(withAttributes: [.font: font]).width
            let progress = calculateProgress(note: note, currentTime: currentTime)
            
            // Xuống dòng nếu cần
            if currentX + wordWidth > maxWidth && !currentLine.isEmpty {
                lines.append(currentLine)
                currentLine = []
                currentX = 0
                currentY += lineHeight
            }
            
            let rect = CGRect(x: currentX, y: currentY, width: wordWidth, height: lineHeight)
            currentLine.append(WordLayout(text: text, rect: rect, progress: progress))
            currentX += wordWidth + spaceWidth
        }
        
        if !currentLine.isEmpty {
            lines.append(currentLine)
        }
        
        return lines
    }
    
    private func calculateProgress(note: Note, currentTime: TimeInterval) -> CGFloat {
        let noteStart = note.startTime
        let noteEnd = note.startTime + note.duration
        
        if currentTime < noteStart { return 0 }
        if currentTime >= noteEnd { return 1.0 }
        
        let duration = noteEnd - noteStart
        return duration > 0 ? CGFloat((currentTime - noteStart) / duration) : 0
    }
    
    private func calculateVerticalOffset(lines: [[WordLayout]], containerHeight: CGFloat) -> CGFloat {
        guard let lastLine = lines.last, let lastWord = lastLine.last else { return 0 }
        let totalHeight = lastWord.rect.maxY
        return max(0, (containerHeight - totalHeight) / 2)
    }
    
    private func drawLines(
        lines: [[WordLayout]],
        yOffset: CGFloat,
        containerWidth: CGFloat,
        color: UIColor,
        context: UIGraphicsImageRendererContext
    ) {
        let font = UIFont.roboto(.medium, size: 24)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraphStyle
        ]
        
        for line in lines {
            let lineWidth = line.last?.rect.maxX ?? 0
            let xOffset = (containerWidth - lineWidth) / 2
            
            for word in line {
                let wordRect = word.rect.offsetBy(dx: xOffset, dy: yOffset)
                let attributedString = NSAttributedString(string: word.text, attributes: attributes)
                
                context.cgContext.saveGState()
                if word.progress < 1.0 {
                    let clipRect = CGRect(
                        x: wordRect.origin.x,
                        y: wordRect.origin.y,
                        width: wordRect.width * word.progress,
                        height: wordRect.height
                    )
                    context.cgContext.clip(to: clipRect)
                }
                attributedString.draw(in: wordRect)
                context.cgContext.restoreGState()
            }
        }
    }
    
    private struct WordLayout {
        let text: String
        let rect: CGRect
        let progress: CGFloat
    }
    
    // MARK: - Update
    func update(notes: [Note], currentTime: TimeInterval) {
        currentNotes = notes
        self.currentTime = currentTime
        
        guard validateBounds() else { return }
        guard !notes.isEmpty else {
            hideLayers()
            return
        }
        
        guard shouldUpdate(currentTime: currentTime) else { return }
        
        updateFrames()
        let textSize = calculateTextSize()
        let (needsRedraw1, needsRedraw2) = checkCache(notes: notes, textSize: textSize, currentTime: currentTime)
        
        renderImages(
            notes: notes,
            textSize: textSize,
            currentTime: currentTime,
            needsRedraw1: needsRedraw1,
            needsRedraw2: needsRedraw2
        )
    }
    
    private func validateBounds() -> Bool {
        guard bounds.width > 0, bounds.height > 0 else {
            setNeedsLayout()
            return false
        }
        return true
    }
    
    private func hideLayers() {
        textLayer1.isHidden = true
        textLayer2.isHidden = true
    }
    
    private func shouldUpdate(currentTime: TimeInterval) -> Bool {
        let timeDiff = abs(currentTime - lastRenderedTime)
        return timeDiff >= updateThreshold || lastRenderedTime < 0
    }
    
    private func calculateTextSize() -> CGSize {
        // Render với đúng size của bounds để tránh bị bóp méo
        return CGSize(
            width: max(1, bounds.width),
            height: max(1, bounds.height)
        )
    }
    
    private func checkCache(notes: [Note], textSize: CGSize, currentTime: TimeInterval) -> (Bool, Bool) {
        let notesText = notes.compactMap { $0.text }.joined(separator: " ")
        let needsRedraw1 = cachedText != notesText || cachedSize != textSize
        
        let currentProgresses = notes.compactMap { note -> CGFloat? in
            guard note.text != nil else { return nil }
            return calculateProgress(note: note, currentTime: currentTime)
        }
        
        let progressChanged = lastRenderedProgress.count != currentProgresses.count ||
                             zip(lastRenderedProgress, currentProgresses).contains { abs($0 - $1) > 0.02 }
        
        return (needsRedraw1, needsRedraw1 || progressChanged)
    }
    
    private func renderImages(
        notes: [Note],
        textSize: CGSize,
        currentTime: TimeInterval,
        needsRedraw1: Bool,
        needsRedraw2: Bool
    ) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let image1 = needsRedraw1 ? self.drawTextImage(
                notes: notes,
                currentTime: Double.infinity,
                color: .white,
                size: textSize
            ) : nil
            let image2 = needsRedraw2 ? self.drawTextImage(
                notes: notes,
                currentTime: currentTime,
                color: ColorDefine.blue19A4FA.uiColor,
                size: textSize
            ) : nil
            
            DispatchQueue.main.async {
                self.updateLayers(
                    image1: image1,
                    image2: image2,
                    notes: notes,
                    textSize: textSize,
                    currentTime: currentTime,
                    needsRedraw1: needsRedraw1,
                    needsRedraw2: needsRedraw2
                )
            }
        }
    }
    
    private func updateLayers(
        image1: UIImage?,
        image2: UIImage?,
        notes: [Note],
        textSize: CGSize,
        currentTime: TimeInterval,
        needsRedraw1: Bool,
        needsRedraw2: Bool
    ) {
        if needsRedraw1, let cgImage1 = image1?.cgImage {
            cachedImage1 = cgImage1
            textLayer1.contents = cgImage1
            textLayer1.isHidden = false
            cachedText = notes.compactMap { $0.text }.joined(separator: " ")
            cachedSize = textSize
        } else if let cached = cachedImage1 {
            textLayer1.contents = cached
            textLayer1.isHidden = false
        }
        
        if needsRedraw2, let cgImage2 = image2?.cgImage {
            textLayer2.contents = cgImage2
            textLayer2.isHidden = false
            lastRenderedTime = currentTime
            lastRenderedProgress = notes.compactMap { note -> CGFloat? in
                guard note.text != nil else { return nil }
                return calculateProgress(note: note, currentTime: currentTime)
            }
        }
    }

    private func updateFrames() {
        textLayer1.frame = bounds
        textLayer2.frame = bounds
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // Cập nhật lại khi view thay đổi kích thước
        if !currentNotes.isEmpty && bounds.width > 0 && bounds.height > 0 {
            update(notes: currentNotes, currentTime: currentTime)
        }
    }
}
