# Kế hoạch chuyển sang Flutter

## Đã triển khai

- [x] Tạo app Flutter native Android và Windows trong `flutter_app/`.
- [x] Tách app shell, API client, bộ chọn mode, màn camera, editor Báo xưa và màn kết quả thành file riêng.
- [x] Đọc `/api/config` để hiện Image, Collage, Animation, Multicamera và Video riêng.
- [x] Gọi action theo ID và chờ SSE trước khi hiển thị media hoàn tất.
- [x] Nối Báo xưa với plugin, filter và cấu hình in.
- [x] Thêm cấu hình URL backend/plugin và lưu trên thiết bị.
- [x] `flutter analyze` sạch, build Windows thành công và app đã mở trên máy.

## Còn lại

- [ ] Khởi chạy app trên máy quầy và hoàn tất lượt chụp với camera, action `ChupBao1`, filter và máy in đã cấu hình.
- [ ] Kiểm tra mode Collage, Animation và Multicamera bằng camera thật. Đo trạng thái nhiều lần chụp qua SSE.
- [ ] Kiểm tra Flutter app trên Android thật. Cần Android SDK command-line tools và backend/plugin lắng nghe mạng LAN.
- [ ] Bổ sung QR tải ảnh nếu backend share có link phù hợp với thiết bị di động.
- [ ] Chuyển các phần tích hợp còn thiếu từ giao diện HTML cũ nếu vẫn cần, gồm AI Tết/hóa trang và đồng bộ Holobox.
