# Quy ước ứng dụng photobooth Flutter

Ứng dụng chính là Flutter native cho Windows và Android. Không thêm luồng web vào app.

## Cấu trúc

- `flutter_app/lib/main.dart` chỉ khởi tạo ứng dụng.
- `flutter_app/lib/app/` chứa theme và root widget.
- `flutter_app/lib/core/api/` chứa DTO, HTTP, SSE và các lời gọi backend.
- `flutter_app/lib/features/booth/` chứa state của lượt chụp. Mỗi màn độc lập đặt trong `screens/`.
- `flutter_app/assets/` chứa font, dữ liệu mẫu báo và hình dùng trong app.
- Không gom màn hình, tích hợp mạng và state điều khiển vào cùng file. Giữ widget màn hình nhận dữ liệu và callback qua constructor.

## Giao diện photobooth

- Thiết kế ưu tiên cảm ứng, hoạt động ở điện thoại, tablet và kiosk. Nút chính cao tối thiểu 56 logical px, vùng bấm khác tối thiểu 48 × 48 px, có khoảng trống rõ giữa các nút.
- Mỗi bước có một hành động chính. Trên màn hẹp xếp dọc, trên màn rộng đặt preview cạnh điều khiển. Chừa safe area và cho phép cuộn khi bàn phím mở.
- Dùng Material 3 làm bộ component nhất quán. Màu nền tối, màu nhấn đồng vàng và chữ dễ đọc. Họa tiết báo xưa chỉ dùng ở mode Báo xưa.
- Hiện tiến trình, lỗi và thao tác thử lại. Không gửi lặp action trong lúc chờ backend. Hỗ trợ điều hướng bàn phím và reduced motion khi có animation.

## Backend và vòng đời

- Lấy action từ `/api/config`, gọi `/api/actions/{id}`, nhận hoàn tất qua SSE `/api/sse` và lấy media qua `/media/full/{id}`.
- Dùng URL backend và plugin do người vận hành cấu hình trong app. Thiết bị Android cần địa chỉ LAN của máy backend. Plugin Báo xưa cần bind vào interface LAN khi app chạy trên thiết bị khác.
- Đóng stream, controller camera và HTTP client lúc rời vòng đời. Bỏ qua kết quả của lượt cũ khi khách chụp lại hoặc bắt đầu lượt mới.
- Video là chế độ quay riêng. Không gộp Video vào các mode chụp ảnh tĩnh.
