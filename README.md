# VuonAI Photobooth

Ứng dụng photobooth Flutter native nằm trong `flutter_app/`, hỗ trợ Windows và Android. Màn mode lấy danh sách action trực tiếp từ photobooth backend.

## Chạy app

```powershell
cd flutter_app
flutter pub get
flutter run -d windows
```

Android cần Android SDK command-line tools và thiết bị/emulator. Trên emulator, app mặc định gọi backend tại `10.0.2.2:8002`. Trên điện thoại thật, mở Cài đặt kết nối trong app và nhập IP LAN của máy photobooth cùng cổng backend `8002` và plugin Báo xưa `8001`.

Backend photobooth cần lắng nghe địa chỉ LAN bằng `--host 0.0.0.0`. Để Flutter trên thiết bị khác gọi plugin Báo xưa, đặt `BAO_XUA_HOST=0.0.0.0` khi chạy backend. Mặc định plugin chỉ lắng nghe loopback. Cho phép các cổng này qua firewall của máy photobooth.

## Kiểm tra

```powershell
cd flutter_app
flutter analyze
flutter build windows
```

`khach/`, `holobox/` và các file HTML cũ còn trong repo là giao diện tĩnh trước đây. App Flutter không dùng các route web đó.
