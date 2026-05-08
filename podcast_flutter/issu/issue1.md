# Issue #1: YouTube Audio Download — Progress Bar 0% & Stream Hang

## Mô tả vấn đề

Khi user nhấn "Download Audio" trong modal paste URL:
- Thanh progress bar luôn ở **0%** và không tải xuống được
- `streamsClient.get(streamInfo)` gọi xong nhưng **không bao giờ trả về data** (hang vĩnh viễn)
- Download trực tiếp qua `HttpClient` / `Dio` thì bị **HTTP 403 Forbidden**

## Nguyên nhân gốc

### 1. YouTube Attestation Block (Nguyên nhân chính)

YouTube gần đây yêu cầu **attestation** (chứng minh thiết bị thật) cho client `ANDROID`. Kết quả:
- `getManifest()` vẫn trả về danh sách stream URLs bình thường ✅
- Nhưng khi tải thực tế từ các URL có `c=ANDROID` → bị **block 403** ❌
- `streamsClient.get()` nội bộ cũng bị block nhưng **không throw error**, chỉ hang im lặng

Đây là vấn đề chung của hệ sinh thái `youtube_explode` / `yt-dlp`, không riêng app này.

### 2. `await Future.delayed(Duration.zero)` trong stream loop

Code ban đầu có `await Future.delayed(Duration.zero)` trong vòng `await for` để yield event loop cho UI repaint. Tuy nhiên điều này có thể gây **backpressure/deadlock** với stream từ YouTube.

### 3. Chọn sai stream — bitrate quá thấp

`sortByBitrate()` sắp xếp **giảm dần** (cao → thấp), nhưng code dùng `.last` (nghĩ là tăng dần) → luôn chọn stream **bitrate thấp nhất** (31 Kbit/s thay vì 128+ Kbit/s).

### 4. File 0 bytes được lưu vào DB

Khi download thất bại (403), code vẫn lưu file rỗng 0 bytes vào DB → player cố phát file rỗng → crash `ExoPlayer: UnrecognizedInputFormatException`.

---

## Quá trình debug

### Bước 1: Xóa `await Future.delayed(Duration.zero)`
- **Kết quả:** Vẫn hang → không phải nguyên nhân duy nhất

### Bước 2: Thêm debug log chi tiết
- Log tất cả available streams (container, bitrate, codec)
- Log "First chunk received" để xác nhận stream có trả data không
- Log "Starting stream download..." để biết code đã đến bước nào
- **Phát hiện:** Log dừng sau "Starting stream download..." — không bao giờ nhận chunk đầu tiên

### Bước 3: Fix `sortByBitrate()` direction
- Đổi `.last` → `.first` để chọn stream bitrate cao nhất
- **Kết quả:** Chọn đúng 128 Kbit/s thay vì 31 Kbit/s, nhưng vẫn hang

### Bước 4: Thử `.listen()` + `Completer` thay `await for`
- **Kết quả:** Vẫn hang → vấn đề không phải backpressure

### Bước 5: Thử download trực tiếp bằng `HttpClient`
- **Kết quả:** HTTP 403 — YouTube block request không có auth

### Bước 6: Thêm YouTube User-Agent header
- Header: `com.google.android.youtube/19.29.37 (Linux; U; Android 11) gzip`
- **Kết quả:** Vẫn 403 — vấn đề không phải headers

### Bước 7: Thử Range request (`bytes=0-...`)
- **Kết quả:** Vẫn 403

### Bước 8: Thử Dio download
- **Kết quả:** Vẫn 403

### Bước 9: Upgrade youtube_explode_dart v2.5.2 → v3.0.5
- **Kết quả:** Vẫn hang — package mới hơn nhưng cùng vấn đề

### Bước 10: Hỏi Oracle → Tìm ra root cause
Oracle xác nhận: **YouTube block `c=ANDROID` stream URLs do attestation enforcement**.
Giải pháp: dùng `YoutubeApiClient.androidVr` để lấy manifest.

---

## Cách fix

### Fix 1: Dùng `androidVr` client để lấy manifest

```dart
// BEFORE (bị block):
final manifest = await yt.videos.streamsClient.getManifest(videoId);

// AFTER (hoạt động):
final manifest = await yt.videos.streamsClient.getManifest(
  videoId,
  ytClients: [YoutubeApiClient.androidVr],
);
```

**Lý do:** `androidVr` giả lập YouTube trên kính VR — YouTube chưa áp dụng attestation cho VR client.

### Fix 2: Filter bỏ stream `c=ANDROID`

```dart
final audioStreams = allAudio
    .where((s) => s.url.queryParameters['c'] != 'ANDROID')
    .toList();
```

### Fix 3: Fix thứ tự sort bitrate

```dart
// sortByBitrate() sắp xếp GIẢM DẦN → .first = cao nhất
final streamInfo = mp4Streams.isNotEmpty ? mp4Streams.first : audioStreams.first;
```

### Fix 4: Validate file size trước khi lưu DB

```dart
if (fileSize == 0) {
  await file.delete();
  throw Exception('Download failed: file is empty (0 bytes)');
}
```

### Fix 5: Thêm timeout cho stream download

```dart
final stream = yt.videos.streamsClient.get(streamInfo).timeout(
  const Duration(seconds: 30),
  onTimeout: (sink) {
    sink.addError(TimeoutException('No data received within 30 seconds'));
    sink.close();
  },
);
```

### Fix 6: Xóa `await Future.delayed(Duration.zero)`

Không cần yield event loop trong stream loop — gây risk deadlock.

---

## Files thay đổi

| File | Thay đổi |
|------|----------|
| `lib/services/youtube_download_service.dart` | Toàn bộ logic download: client selection, stream filtering, download method, error handling |
| `pubspec.yaml` | Upgrade `youtube_explode_dart: ^2.5.2` → `^3.0.5` |

---

## Kiến thức rút ra

1. **YouTube API không đồng nhất:** Manifest API và Stream download là 2 layer khác nhau — manifest thành công không đảm bảo download được.
2. **`c=ANDROID` attestation:** YouTube đang dần enforce attestation cho Android client, nhưng chưa cho VR/TV client.
3. **`sortByBitrate()` giảm dần:** Hàm này sort từ cao → thấp, dùng `.first` để lấy cao nhất.
4. **Luôn validate output:** Không bao giờ lưu file 0 bytes vào DB.
5. **Luôn có timeout:** Stream từ bên thứ 3 có thể hang — cần timeout để fail fast.
6. **Debug có hệ thống:** Log từng bước (manifest → stream selection → first chunk → progress → complete) giúp xác định chính xác điểm lỗi.
