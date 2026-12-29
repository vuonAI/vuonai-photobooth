# vuonai-photobooth

Giao diện quầy chụp ảnh báo xưa, trang tĩnh, không cần dựng.

- `khach/`: màn hình khách. Màn đầu cho chọn mục: Báo xưa (đứng trong khung báo, chụp, tòa soạn, ra báo) hoặc Ảnh Tết
  (chụp một lần, AI vẽ sáu ảnh). Máy chủ chưa bật AI thì vào thẳng Báo xưa
- `holobox/`: màn hình thứ hai cho hộp hologram đứng 9:16
- `mau/`: bản nhỏ của 10 mẫu báo, do kho máy chủ vẽ ra

Máy chủ (camera, ghép báo, in): [vuonai-photobooth-be](https://github.com/vuonAI/vuonai-photobooth-be).

Mở trên trang tĩnh như Vercel thì giao diện tự chạy bản xem thử: dùng camera của trình duyệt, ghép báo ngay trên trang,
không lưu ảnh và không in. Muốn Holobox đổi theo màn hình khách thì mở hai trang trong cùng một trình duyệt.

Xem trên máy: `python3 -m http.server 8080` rồi mở http://localhost:8080/khach/index.html
