# Code Standards

Last updated: 2026-03-19

## Core Principles
- YAGNI
- KISS
- DRY
- Ưu tiên code chạy đúng, dễ đọc, dễ sửa

## File Organization
- Theo feature với Flutter: `lib/features/<feature>/`
- Service dùng cho concern xuyên suốt đặt ở `lib/services/`
- Backend chia theo `routes/`, `services/`, `repositories/`, `config/`, `middleware/`
- Tên file dùng kebab-case hoặc tên đang theo convention framework; file mới phải mô tả rõ mục đích

## File Size
- Code file nên dưới 200 LOC khi hợp lý
- Nếu file dài và có ranh giới logic rõ, tách module
- Không tách gượng ép với markdown/config nhỏ

## Flutter Rules
- UI chỉ giữ state trình bày; business logic nằm trong ViewModel/service
- ViewModel kế thừa `ChangeNotifier`
- Dispose đầy đủ `Timer`, `Controller`, `StreamSubscription`
- Ưu tiên route constants + router tập trung
- Không thêm mock/fake để “qua build” nếu feature đòi hỏi dữ liệu thật

## Backend Rules
- Validate input ở route layer
- Logic truy cập dữ liệu nằm ở repository/service
- Trả HTTP status hợp lý
- Không nhét SQL rải rác ngoài repository/schema nếu tránh được

## Error Handling
- Dùng `try/catch` cho IO, network, parser, persistence
- Log đủ để debug nhưng không lộ secret
- Với lỗi user-facing, trả message rõ ràng và giữ app không crash

## Naming
- Domain language phải nhất quán
- Nếu business đã đổi từ `subscribe/subscription` sang `follow/following`, cần đổi đồng bộ UI text và state naming ở các điểm chạm người dùng

## Dependencies
- Tái dùng service đang có trước khi thêm package mới
- Chỉ thêm dependency khi có giá trị rõ ràng

## Testing
- Trước khi merge: chạy ít nhất `flutter analyze`
- Khi có test: không bỏ qua test fail để ép pass
- Ưu tiên test các flow search, import, queue, playback state và persistence

## Documentation
- `README.md` và `docs/` ở root là source of truth
- Khi feature, architecture hoặc workflow thay đổi đáng kể, cập nhật docs liên quan
