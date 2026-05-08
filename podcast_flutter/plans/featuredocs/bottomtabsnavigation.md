# Bottom Tab Navigation — Feature Documentation

> File: `lib/features/bottom_navigator.dart`  
> Cập nhật: 2026-02-26

---

## 🎨 Visual Design

| Tính năng | Chi tiết |
|-----------|---------|
| **Floating** | Nav bar nổi, không dính đáy — padding `20px` hai bên, `12px` từ bottom safe area |
| **Glassmorphism** | `BackdropFilter blur(20,20)` — content phía sau bị mờ xuyên qua nav bar |
| **Dark glass** | Background `#1E293B` opacity `0.85` — tối nhưng bán trong suốt |
| **Rounded corners** | Bo tròn `28px` — dạng pill/capsule |
| **Drop shadow** | `blurRadius 24` tạo chiều sâu |
| **Border** | Viền `#334155` mỏng tách biệt với background |

---

## 💊 Liquid Pill Indicator

| Tính năng | Chi tiết |
|-----------|---------|
| **Liquid stretch** | Pill phình to giữa 2 tab theo **sin curve** — đạt đỉnh lúc giữa, rồi co lại |
| **Real-time tracking** | Pill bám theo ngón tay khi kéo trên nav bar |
| **Elastic snap** | `Curves.elasticOut` — pill "nảy" nhẹ khi snap về tab |
| **Glow effect** | Box shadow xanh nhạt khi tab đang active |
| **Pill geometry** | Min width `52px`, max width `84px` khi stretch |

---

## 🎮 Interaction

| Tính năng | Chi tiết |
|-----------|---------|
| **Tap** | Bấm icon để chuyển tab |
| **Drag trên nav bar** | Kéo ngang → pill bám theo ngón tay real-time |
| **Swipe trên màn hình** | Vuốt nhanh (velocity > `600`) trên body → chuyển tab |
| **Velocity snap** | Nhận biết hướng và tốc độ kéo để snap đúng tab |

---

## 🖼️ Icons

| Tính năng | Chi tiết |
|-----------|---------|
| **Outlined → Filled** | Icon chuyển từ `_outlined` → `_filled` khi active |
| **Color interpolation** | Màu lerp liên tục `#64748B` → `#3B82F6` theo khoảng cách pill |
| **Icon set** | `explore` / `library_music` / `settings` |

---

## 📜 Scroll-Through Effect

| Tính năng | Chi tiết |
|-----------|---------|
| **extendBody** | Content extend xuống phía sau nav bar |
| **Pass-through** | Khi scroll, content trôi qua dưới nav → glassmorphism blur kích hoạt |
| **Dynamic bottom padding** | `MediaQuery.padding.bottom + 16` — item cuối list luôn accessible |
| **Consistent** | Áp dụng đồng nhất trên Explore, My Library (Subscriptions + Downloads), Settings |

---

## 🔧 Implementation Notes

```dart
// Điểm chính trong BottomNavigator
Scaffold(
  extendBody: true,           // Content extend dưới nav bar
  bottomNavigationBar: _LiquidNavBar(...),
)

// Liquid pill stretch formula
final stretch = math.sin(frac * math.pi); // sin curve, peak ở giữa
final pillWidth = minPill + (maxPill - minPill) * stretch; // 52–84px

// Icon color interpolation
final proximity = 1.0 - (liquidPos - i).abs().clamp(0.0, 1.0);
final color = Color.lerp(inactiveColor, activeColor, proximity);
```

---

## 💡 Potential Future Ideas

- [ ] **Haptic feedback** — rung nhẹ khi snap sang tab mới
- [ ] **Badge count** — hiển thị số thông báo trên icon
- [ ] **Hide on scroll** — nav bar ẩn khi scroll xuống, hiện lại khi scroll lên
- [ ] **Custom tab transitions** — hiệu ứng chuyển screen khi đổi tab
- [ ] **Tab previews** — long press để preview nội dung tab
