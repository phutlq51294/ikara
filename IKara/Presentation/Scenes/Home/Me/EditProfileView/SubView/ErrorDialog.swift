import SwiftUI

struct ErrorDialog: View {
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            // Background overlay
            Color.black.opacity(0.5)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    // Không cho phép tắt bằng cách tap background
                }
            
            // Dialog content
            VStack(spacing: 20.h) {
                // Tiêu đề
                Text(Localization.updateFailed.localizedString)
                    .font(.roboto(size: 18.h))
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                
                // Nội dung lỗi
                Text(message)
                    .font(.roboto(size: 14.h))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 10.w)
                
                // Nút đóng
                Button(action: {
                    onDismiss()
                }) {
                    Text(Localization.close.localizedString)
                        .font(.roboto(size: 16.h))
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .frame(width: 120.w, height: 40.h)
                        .background(Color.red)
                        .cornerRadius(8.w)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(24.w)
            .frame(width: 300.w)
            .background(Color.white)
            .cornerRadius(12.w)
            .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 8)
        }
        .zIndex(1000) // Đảm bảo dialog hiển thị trên cùng
    }
}

#Preview {
    ErrorDialog(
        message: "Mỗi lần đổi tên cách nhau 90 ngày",
        onDismiss: {}
    )
    } 
