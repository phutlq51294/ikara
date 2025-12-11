# Pitch Range Detector

## Tổng quan
- `PitchRangeDetector` sử dụng `AVAudioEngine` để thu âm micro 5–10 giây và ước lượng nốt nhạc theo thời gian thực.
- `PitchAnalyzer` (thuật toán YIN thuần Swift + Accelerate) trả về `PitchSample`, sau đó `PitchStatsAggregator` lọc nhiễu và tạo `PitchRangeResult`.
- Giao diện người dùng (`PitchRangeView`) nằm trong `Presentation/Scenes/Home/Practice/PitchRange` và được mở bằng `NavigationLink` từ tab Luyện tập.

## Luồng xử lý
1. `PitchRangeViewModel` gọi `detector.start(maxDuration:)`, đồng thời thiết lập callback `onSample` và `onFinish`.
2. `PitchRangeDetector` cấu hình `AVAudioSession`, cài `installTap` cho `inputNode` và đưa buffer sang hàng đợi xử lý nền.
3. `PitchAnalyzer.analyze(buffer:)` ước lượng tần số cơ bản và trả về `PitchSample` (frequency, confidence, rms).
4. `PitchStatsAggregator.append(sample:at:)` làm mượt và lưu `PitchMeasurement`, đồng thời gửi dữ liệu về UI để cập nhật nhanh nhất/thấp nhất.
5. Khi hết thời gian hoặc người dùng dừng:
   - Nếu đủ dữ liệu: `PitchRangeResult` gồm nốt thấp nhất, cao nhất, quãng bán cung và lịch sử mẫu.
   - Nếu chưa đủ dữ liệu: `onFinish` nhận `nil`, ViewModel hiện thông báo thử lại.

## Tùy chỉnh nhanh
| Thành phần | Vị trí | Ghi chú |
| --- | --- | --- |
| Thời lượng mặc định | `PitchRangeViewModel.startDetection(maxDuration:)` | Mặc định 8 giây. |
| Giới hạn tần số | `PitchAnalyzer(minFrequency:maxFrequency:)` | Điều chỉnh cho đối tượng người dùng (ví dụ trẻ em). |
| Ngưỡng độ tin cậy | `PitchStatsAggregator(minConfidence:)` | Tăng để lọc nhiễu mạnh hơn, giảm nếu giọng nhỏ. |
| Cửa sổ làm mượt | `PitchStatsAggregator(smoothingWindow:)` | Control mức độ ổn định giữa các mẫu. |

## Lưu ý triển khai
- `onSample` và `onFinish` luôn trả về trên main thread nên có thể cập nhật UI trực tiếp.
- Bộ phân tích chạy trên hàng đợi riêng (`processingQueue`) để không block audio thread.
- Khi rời `PitchRangeView`, luôn gọi `stopDetection()` để dừng engine và giải phóng `AVAudioSession`.
