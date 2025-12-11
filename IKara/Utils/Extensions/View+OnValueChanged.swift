import SwiftUI
import Combine

extension View {
    @ViewBuilder
    func onValueChanged<T: Equatable>(of value: T, perform onChange: @escaping (T) -> Void) -> some View {
        if #available(iOS 14.0, *) {
            self.onChange(of: value, perform: onChange)
        } else {
            // Fallback cho iOS 13: sử dụng State để theo dõi thay đổi
            self.background(
                ValueChangeDetector(value: value, onChange: onChange)
            )
        }
    }
}

// MARK: - ValueChangeDetector cho iOS 13
private struct ValueChangeDetector<T: Equatable>: View {
    let value: T
    let onChange: (T) -> Void
    @State private var previousValue: T
    
    init(value: T, onChange: @escaping (T) -> Void) {
        self.value = value
        self.onChange = onChange
        self._previousValue = State(initialValue: value)
    }
    
    var body: some View {
        Color.clear
            .onReceive(Just(value)) { _ in
                // Kiểm tra thay đổi khi value được cập nhật
                if previousValue != value {
                    onChange(value)
                    previousValue = value
                }
            }
    }
}
