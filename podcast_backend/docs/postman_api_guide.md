# 📘 Hướng dẫn Test API Podcast Backend (Postman)

Tài liệu này tổng hợp toàn bộ **11 API** hiện có trong dự án và hướng dẫn một luồng (flow) test hợp lý nhất trên Postman.

## ⚙️ Cài đặt Môi trường (Environment) trong Postman
Để test dễ dàng, hãy tạo một Environment trong Postman và thêm biến sau:
- `base_url`: `http://localhost:3000/api`

---

## 🚀 Flow Test Từng Bước (11 API)

### Bước 1: 🔐 Lấy Token Xác Thực
Đăng nhập để lấy token sử dụng cho các API yêu cầu quyền.
- **API (1/11)**: `POST {{base_url}}/auth/login`
- **Body (JSON)**:
  ```json
  {
      "device_id": "test_device_001"
  }
  ```
- **Hành động**: Copy chuỗi `token` nhận được. Vào tab **Authorization** của các API cần quyền (hoặc set ở cấp độ Collection), chọn loại **Bearer Token** và dán token vào.

### Bước 2: ➕ Thêm Podcast Mới (Yêu cầu Token)
- **API (2/11)**: `POST {{base_url}}/podcasts/add`
- **Auth**: Bearer Token (từ Bước 1)
- **Body (JSON)**:
  ```json
  {
      "feedUrl": "https://feeds.simplecast.com/54nAGcIl"
  }
  ```
  *(Có thể thay bằng link RSS hợp lệ khác)*
- **Hành động**: Ghi lại số `id` của podcast vừa được tạo (VD: `id: 1`).

### Bước 3: 📋 Xem Danh sách Podcast
Kiểm tra xem podcast vừa thêm đã hiển thị chưa.
- **API (3/11)**: `GET {{base_url}}/podcasts?page=1&limit=10`
- **Kỳ vọng**: Trả về danh sách podcast kèm thông tin phân trang.

### Bước 4: 🔍 Chi tiết Podcast & Danh sách Tập (Gộp)
Lấy thông tin podcast kèm theo 50 tập mới nhất. Thay `:id` bằng ID lấy ở Bước 2.
- **API (4/11)**: `GET {{base_url}}/podcasts/:id` (VD: `/podcasts/1`)
- **Kỳ vọng**: Trả về chi tiết podcast và mảng `episodes`.

### Bước 5: 📻 Phân trang Tập phim (Cách 1)
Lấy danh sách tập phim của podcast với phân trang.
- **API (5/11)**: `GET {{base_url}}/podcasts/:id/episodes?page=1&limit=5` (VD: `/podcasts/1/episodes...`)
- **Hành động**: Ghi lại một `id` của episode bất kỳ trong danh sách (VD: `episode_id: 15`).

### Bước 6: 📻 Phân trang Tập phim có kèm Thông tin Podcast (Cách 2)
Tương tự bước 5 nhưng object trả về có bọc thêm thông tin của podcast gốc.
- **API (6/11)**: `GET {{base_url}}/episodes/podcast/:id?page=1&limit=5` (VD: `/episodes/podcast/1...`)
- **Kỳ vọng**: Trả về phân trang tập phim kèm block `"podcast": {...}` ở đầu.

### Bước 7: 🎧 Chi tiết 1 Tập phim (Episode)
Xem thông tin chi tiết một tập cụ thể. Thay `:id` bằng Episode ID lấy được từ Bước 5.
- **API (7/11)**: `GET {{base_url}}/episodes/:id` (VD: `/episodes/15`)
- **Kỳ vọng**: Trả về URL audio, độ dài, mô tả của tập phim.

### Bước 8: 🔎 Tìm kiếm Podcast
Test chức năng tìm kiếm podcast.
- **API (8/11)**: `GET {{base_url}}/podcasts/search?q=news` 
  *(Thay chữ "news" bằng từ khoá có trong podcast của bạn)*

### Bước 9: 🔎 Tìm kiếm Tập phim (Episode)
Test chức năng tìm kiếm nội dung tập phim.
- **API (9/11)**: `GET {{base_url}}/episodes/search?q=interview`
  *(Thay chữ "interview" bằng từ khoá phù hợp)*

### Bước 10: 🗑️ Xóa 1 Tập phim (Yêu cầu Token)
- **API (10/11)**: `DELETE {{base_url}}/episodes/:id` (VD: `/episodes/15`)
- **Auth**: Bearer Token (từ Bước 1)
- **Kỳ vọng**: Trả về `"message": "Episode deleted successfully"`.

### Bước 11: 🗑️ Xóa Podcast (Yêu cầu Token)
Lưu ý: Do database cài đặt `ON DELETE CASCADE`, xóa podcast sẽ xóa luôn toàn bộ tập phim của nó.
- **API (11/11)**: `DELETE {{base_url}}/podcasts/:id` (VD: `/podcasts/1`)
- **Auth**: Bearer Token (từ Bước 1)
- **Kỳ vọng**: Trả về `"message": "Podcast deleted successfully"`. Chạy lại Bước 3 sẽ không còn thấy podcast này.
