# On-Device RSS Import Implementation Plan

Implement RSS feed parsing directly on the Flutter client to provide a rich preview before subscribing.

## Structure
- [Phase 01: Setup Environment & Dependencies](phase-01-setup-environment.md)
- [Phase 02: Implement RssService](phase-02-implement-rss-service.md)
- [Phase 03: Update ApiService with /podcasts/add](phase-03-update-api-service.md)
- [Phase 04: Update UI Modal Logic](phase-04-update-ui-modal.md)

- Clicking "Subscribe" successfully adds the podcast via backend API.

## Validation Log

### Session 1 — 2026-03-03
**Trigger:** Initial plan validation
**Questions asked:** 2

#### Questions & Answers

1. **[Architecture/Error Handling]** Khi người dùng nhập một URL không hợp lệ hoặc RSS bị lỗi 404/500, bạn muốn UI xử lý thế nào?
   - Options: A. Chỉ hiện SnackBar báo lỗi chung chung "Không thể tải RSS". (Recommended cho MVP) | B. Hiện chi tiết mã lỗi | C. Tự động thử lại
   - **Answer:** A
   - **Rationale:** Giữ UI gọn gàng và không làm user bị bối rối bởi các mã lỗi mạng.

2. **[Architecture/Performance]** Quá trình fetch và parse RSS XML có thể mất 1-3 giây. Lời gọi này nên kích hoạt khi nào?
   - Options: A. Khi user bấm nút trên bàn phím (hoặc ngưng go 1 giây). | B. Bấm nút riêng để check.
   - **Answer:** A
   - **Rationale:** Mang lại UX mượt mà giống bản thiết kế gốc (Auto-detecting). Chấp nhận việc có thể tốn thêm vài HTTP request nếu user gõ tay thay vì Paste.

#### Confirmed Decisions
- Error Handling: SnackBar báo lỗi chung chung (Option 1A).
- Parsing trigger: Debounce 1 giây khi gõ hoặc bắt sự kiện Done trên bàn phím (Option 2A).

#### Action Items
- [x] Áp dụng logic Debounce 1s vào code UI modal.

#### Impact on Phases
- Phase 04: Sẽ triển khai Auto-detect với debounce.
