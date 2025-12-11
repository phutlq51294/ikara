//
//  LyricsTableView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 3/12/25.
//

import SwiftUI

// MARK: - LYRICS TABLE VIEW
class LyricsTableView: UIView {
    private let tableView = UITableView()
    private let adapter = LyricsTableViewAdapter()
    private var currentMaxWidth: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        backgroundColor = .clear
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.dataSource = adapter
        tableView.isScrollEnabled = false
        tableView.delegate = adapter
        tableView.estimatedRowHeight = 80
        tableView.rowHeight = UITableView.automaticDimension
        tableView.sectionHeaderHeight = 0
        tableView.sectionFooterHeight = 0
        tableView.contentOffset = .zero
        tableView.register(LyricsTableViewCell.self, forCellReuseIdentifier: LyricsTableViewCell.reuseIdentifier)

        addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: topAnchor),
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func update(groups: [LyricsGroupInfo], maxWidth: CGFloat, currentTime: TimeInterval) {
        // So sánh nhanh: chỉ kiểm tra count và một vài phần tử đầu/cuối bằng nội dung
        let needsReload = adapter.groups.count != groups.count ||
                         currentMaxWidth != maxWidth ||
                         (!groups.isEmpty && !adapter.groups.isEmpty &&
                          (groups.first?.fullText != adapter.groups.first?.fullText ||
                           groups.first?.startTime != adapter.groups.first?.startTime ||
                           groups.last?.fullText != adapter.groups.last?.fullText ||
                           groups.last?.startTime != adapter.groups.last?.startTime))
        
        currentMaxWidth = maxWidth
        
        // Khi restart (currentTime == 0), reload và scroll về đầu
        let isRestart = currentTime == 0
        adapter.update(groups: groups, maxWidth: maxWidth, currentTime: currentTime, resetIndex: needsReload || isRestart)
        
        if needsReload || isRestart {
            tableView.reloadData()
            if isRestart {
                DispatchQueue.main.async {
                    self.scrollToTop()
                }
            }
        } else {
            adapter.updateCurrentTime(currentTime, tableView: tableView, animated: true)
        }
    }
    
    private func scrollToTop() {
        guard !adapter.groups.isEmpty else { return }
        tableView.layoutIfNeeded()
        let indexPath = IndexPath(row: 0, section: 0)
        tableView.scrollToRow(at: indexPath, at: .top, animated: false)
    }
}

// MARK: - LYRICS TABLE VIEW REPRESENTABLE
struct LyricsTableViewRepresentable: UIViewRepresentable {
    let groups: [LyricsGroupInfo]
    let maxWidth: CGFloat
    let currentTime: TimeInterval

    func makeUIView(context: Context) -> LyricsTableView {
        return LyricsTableView()
    }

    func updateUIView(_ uiView: LyricsTableView, context: Context) {
        uiView.update(groups: groups, maxWidth: maxWidth, currentTime: currentTime)
    }
}

// MARK: - LYRICS TABLE VIEW ADAPTER
class LyricsTableViewAdapter: NSObject, UITableViewDataSource, UITableViewDelegate {
    private(set) var groups: [LyricsGroupInfo] = []
    private var maxWidth: CGFloat = 0
    private var currentTime: TimeInterval = 0
    private var currentIndex: Int?
    private var lastUpdateTime: TimeInterval = -1
    private let updateThreshold: TimeInterval = 0.05 // Chỉ update mỗi 0.05s

    func update(groups: [LyricsGroupInfo], maxWidth: CGFloat, currentTime: TimeInterval, resetIndex: Bool) {
        self.groups = groups
        self.maxWidth = maxWidth
        self.currentTime = currentTime
        if resetIndex || currentIndex == nil {
            self.currentIndex = indexForTime(currentTime)
        }
    }

    private func indexForTime(_ time: TimeInterval) -> Int? {
        // Binary search để tìm nhanh hơn
        var left = 0
        var right = groups.count - 1
        var result: Int?
        
        while left <= right {
            let mid = (left + right) / 2
            let group = groups[mid]
            
            if time >= group.startTime && time < group.endTime {
                return mid
            } else if time < group.startTime {
                right = mid - 1
            } else {
                left = mid + 1
                result = mid // Lưu index gần nhất
            }
        }
        
        return result
    }

    private func scrollRowToTop(_ index: Int, in tableView: UITableView, animated: Bool) {
        let rows = tableView.numberOfRows(inSection: 0)
        guard index >= 0 && index < rows else { return }
        
        tableView.layoutIfNeeded()
        let indexPath = IndexPath(row: index, section: 0)
        tableView.scrollToRow(at: indexPath, at: .top, animated: animated)
    }
    
    func updateCurrentTime(_ time: TimeInterval, tableView: UITableView, animated: Bool) {
        guard !groups.isEmpty else { return }
        
        // Throttle update - chỉ update nếu thời gian thay đổi đáng kể
        let timeDiff = abs(time - lastUpdateTime)
        if timeDiff < updateThreshold && lastUpdateTime >= 0 {
            return
        }
        
        currentTime = time
        lastUpdateTime = time
        let newIndex = indexForTime(time)
        let oldIndex = currentIndex
        
        // Update progress cho cell hiện tại và cell mới (nếu có)
        if let old = oldIndex, old != newIndex {
            if let oldCell = tableView.cellForRow(at: IndexPath(row: old, section: 0)) as? LyricsTableViewCell {
                oldCell.updateProgress(time)
                oldCell.contentView.alpha = 1
            }
        }
        
        if let new = newIndex {
            if let newCell = tableView.cellForRow(at: IndexPath(row: new, section: 0)) as? LyricsTableViewCell {
                newCell.updateProgress(time)
                newCell.contentView.alpha = 1
            }
            
            if let nextCell = tableView.cellForRow(at: IndexPath(row: new + 1, section: 0)) as? LyricsTableViewCell {
                nextCell.contentView.alpha = 1
            }
            
            // Chỉ scroll khi index thay đổi
            if new != oldIndex {
                currentIndex = new
                scrollRowToTop(new, in: tableView, animated: animated)
            }
        } else {
            currentIndex = newIndex
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return groups.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView
            .dequeueReusableCell(
                withIdentifier: LyricsTableViewCell.reuseIdentifier,
                for: indexPath
            ) as? LyricsTableViewCell else {
            return UITableViewCell()
        }
        let group = groups[indexPath.row]
        cell.configure(with: group, currentTime: currentTime)
        cell.contentView.alpha = indexPath.row < 2 ? 1 : 0
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard maxWidth > 0 else { return 60 }
        let group = groups[indexPath.row]
        return lyricsHeight(for: group.fullText, maxWidth: maxWidth)
    }
}

private func lyricsHeight(for text: String, maxWidth: CGFloat) -> CGFloat {
    let font = UIFont.roboto(.medium, size: 24)
    let paragraphStyle = NSMutableParagraphStyle()
    paragraphStyle.alignment = .center
    paragraphStyle.lineBreakMode = .byWordWrapping

    let attributes: [NSAttributedString.Key: Any] = [
        .font: font,
        .paragraphStyle: paragraphStyle
    ]

    let attributedString = NSAttributedString(string: text, attributes: attributes)
    let boundingRect = attributedString.boundingRect(
        with: CGSize(width: maxWidth - 40, height: .greatestFiniteMagnitude),
        options: [.usesLineFragmentOrigin, .usesFontLeading, .usesDeviceMetrics],
        context: nil
    )

    let height = ceil(boundingRect.height) + 10
    return max(40, height)
}
