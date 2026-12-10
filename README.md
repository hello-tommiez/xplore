# XPlore

> **Gamified HRM** — mở app như bước vào một game, không phải một dashboard HR gắn thêm vài widget.

![Status](https://img.shields.io/badge/status-In%20progress-orange) ![Version](https://img.shields.io/badge/version-v2-blue) ![Platform](https://img.shields.io/badge/platform-Web%20%2B%20Mobile-lightgrey) ![Flutter](https://img.shields.io/badge/Flutter-Rive-02569B)

🎨 **Design (Figma, chưa hoàn thiện):** [TM · XPlore — office.ui](https://www.figma.com/design/KNj4jHlpHfg6WYYUGya4Zg/TM-%C2%B7-XPlore?node-id=343-3897)

---

## Chạy dự án (Flutter + Rive)

Repo chỉ giữ mã nguồn; các thư mục nền tảng (`web/`, `android/`, `ios/`…) được tạo lại khi cần.

```bash
flutter create . --project-name xplore
flutter pub get
flutter run -d chrome
```

```
lib/
  main.dart            # App, theme XPlore, màn hình Office Lobby
  game_state.dart      # Logic game: check in, quest, Boon, XP, streak, season chest
  rive_character.dart  # Nhân vật Rive (+ nhân vật vẽ tạm khi chưa có file .riv)
assets/
  fonts/               # Dela Gothic One (heading), Grandstander (body)
  rive/character.riv   # Export từ Rive editor (tự thêm vào)
```

### Nhân vật Rive

Xuất file từ [Rive](https://rive.app) thành `assets/rive/character.riv`, artboard chính có state machine tên **`Office`** với 2 input:

| Input | Kiểu | Khi nào |
|---|---|---|
| `working` | Boolean | `true` sau khi Check in, `false` khi End day |
| `celebrate` | Trigger | Mỗi lần nộp quest / mở Season Chest |

Chưa có file `.riv` thì app tự hiện nhân vật vẽ bằng Flutter để vẫn chơi được.

---

## Mục lục

- [Chạy dự án](#chạy-dự-án-flutter--rive)
- [Giới thiệu](#giới-thiệu)
- [Người dùng](#người-dùng)
- [Core loop](#core-loop)
- [Hệ thống game](#hệ-thống-game)
- [Office Lobby](#office-lobby)
- [Màn hình & user flow](#màn-hình--user-flow)
- [Design system](#design-system)
- [Lịch sử phiên bản](#lịch-sử-phiên-bản)
- [Roadmap](#roadmap)

---

## Giới thiệu

XPlore là ứng dụng quản lý nhân sự (HRM) được thiết kế lại theo hướng game. Công việc được giao dưới dạng **quest**, hoàn thành quest nhận **Boon** (điểm đổi quà) và **XP** (kinh nghiệm), còn màn hình chính là một **văn phòng ảo** nơi nhân vật của bạn đang làm việc tại bàn.

**Mục tiêu:** giảm áp lực, tăng động lực làm việc và ghi nhận đóng góp một cách minh bạch — mà không theo dõi màn hình hay đo tốc độ.

**Nguyên tắc thiết kế**

- Cảm giác *vào game* ngay từ lúc mở app (game lobby), không phải dashboard.
- Thưởng cố định theo quest — **làm nhanh hơn không được nhiều điểm hơn**.
- Không chụp màn hình / tracking máy tính, vì nhiều vai trò (ví dụ HR đi phỏng vấn) ít dùng máy.
- Thăng cấp gắn với **đánh giá năng lực thật**, không chỉ cày điểm.

---

## Người dùng

Toàn bộ nhân viên trong công ty: Staff, Leader, Manager, Director/CEO, HR, Kế toán…

| Tier | Ghi chú |
|---|---|
| **Talent** (Staff, Intern → Senior) | Giới tính nhân vật lấy theo hồ sơ HR |
| **Leader** | Giao quest cho team |
| **Manager** | |
| **CEO / Director** | |

Mỗi tier có 2 nhân vật (nam/nữ) → **8 nhân vật mặc định**, cùng một tông da châu Á. Mỗi level có trang phục công sở riêng, đổi được hằng ngày.

---

## Core loop

```
Check in ──► Nhận quest ──► Làm việc ──► Nộp quest (proof + note)
   ▲                                          │
   │                                          ▼
Trang trí bàn ◄── Đổi quà / Mở rương ◄── Nhận Boon + XP
   │
   └──► Streak ngày làm việc ──► End day
```

---

## Hệ thống game

### 🎯 Quest
- Leader/Manager giao việc dưới dạng quest. Ví dụ: Design Lead giao *"Thiết kế feature A trong 4h"*.
- Nhân viên nộp **proof** (link / file deliverable) kèm **note**.
- Phần thưởng cố định, ví dụ: **+20 Boon · +10 XP**.

### 🪙 Boon — tiền tệ trong app
| Loại | Cách nhận | Quy tắc |
|---|---|---|
| **Earned Boon** | Hoàn thành quest, event, ngày lễ, sinh nhật | Cộng vào tổng, dùng đổi quà / item |
| **Gift Boon** | Mỗi người 100 Boon/tháng | Hết hạn cuối tháng · không tính vào tổng của mình · không tự tặng · có giới hạn mỗi người nhận · **bắt buộc kèm lời cảm ơn** |

### ⭐ XP & Level
- XP chủ yếu đến từ **performance review**; quest chỉ cho một lượng XP nhỏ.
- Level gắn với **seniority**: nhân viên mới (ví dụ Senior Designer) vào thẳng level tương ứng, không bắt đầu từ Intern.
- **Promotion Gate:** muốn vượt qua mốc level phải qua review/test trước, XP đủ thôi chưa đủ.

### 🔥 Streak
Chuỗi ngày check-in liên tiếp trong tuần, hiển thị theo từng ngày.

### 🎁 Season Chest
Rương theo mùa, mở khi đạt tiến độ; phần thưởng là Boon / item.

### 📚 Company Library
Kệ sách trong Lobby hiển thị sách bạn đã đọc từ thư viện công ty, đồng thời là nơi **mượn / trả sách** (xây văn hoá đọc).

---

## Office Lobby

Màn hình chính là văn phòng của người chơi (style vector phẳng, “chunky” kiểu Duolingo). Scene là **một main component 680×632**, gồm phần cố định và các zone để đặt item.

### Phần cố định
- **Character + Chair + Desk**: gộp thành một component, chọn theo **Level** và **Gender**. Ghế màu đen, bàn có màu theo tier.
- **Laptop** (bắt buộc) + **Keyboard** (tuỳ chọn; có keyboard thì laptop phải đặt trên stand).
- **Bookshelf** 2 tầng (Floor · Right) → mở Company Library. Máy in trên kệ chỉ bật cho user **HR / Kế toán**.
- **Name plate** đặt giữa bàn.

### Zone trang trí
| Zone | Loại item |
|---|---|
| Wall · Left / Center / Right | Item ghi nhận: bằng khen, chứng chỉ, kỷ niệm chương, huy chương, kệ cúp |
| Desk · Left / Right | Màn hình, quà lưu niệm công ty (ví dụ thú bông độc quyền) |
| Under Desk | Item dưới gầm bàn |
| Floor · Left | Cây xanh (miễn phí, đổi tự do) |

Item trên bàn có **4 tier theo cấp bậc**: Staff · Leader · Manager · CEO. Item mua bằng Boon có thể là **quà thật từ HR + item ảo tương ứng** trong scene. Item đã sở hữu nằm trong inventory của user (không có tủ chứa trong scene).

---

## Màn hình & user flow

Section `office.ui` — desktop 1440×900, mỗi màn hình kèm ghi chú (`_wf/note`).

| Flow | Màn hình | Mô tả |
|---|---|---|
| **A · Check in** | `01 office.default` → `02 office.start-day` → `03 office.working` | Mở app, bắt đầu ngày làm việc |
| **B · Streak** | `04 office.streak` | Xem chuỗi check-in trong tuần |
| **C · End day** | `05 office.end-day` → `05b office.day-done` | Tổng kết và kết thúc ngày |
| **D · Submit quest** | `06 office.submit-quest` → `07 office.quest-submitted` | Nộp proof + note, xem phần thưởng |
| **E · Season chest** | `08 office.season-chest` → `08b office.reward-claimed` | Tiến độ mùa, mở rương |
| **F · Boon wallet** | `09 office.wallet` | Số dư Boon, Gift Boon còn lại, lịch sử giao dịch |
| **G · Gift Boon** | `15 office.gift-boon` → `15b office.gift-sent` | Chọn người nhận, số Boon, lời cảm ơn |
| **H · Notifications** | `10 office.notifications` | Thông báo |
| **I · Teammate** | `11 office.member` | Xem nhanh thông tin đồng đội |
| **J · Decorate desk** | `12 office.decorate` → `12b office.desk-saved` | Chế độ trang trí theo zone + drawer item |
| **K · Desk item** | `13 office.desk-item` | Chi tiết một item trên bàn |
| **L · Company library** | `14 office.bookshelf` → `16 office.library` | Kệ sách → tìm, mượn, trả sách |

---

## Design system

- Dựng trên **TM's System** (Figma library).
- **UI:** dùng hoàn toàn color + typography của TM's System qua brand mode **XPlore** (bind thẳng vào TM Semantic) → Light/Dark chỉ cần đổi một lần ở Semantic.
- **Icon & illustration** (kể cả decor trong Lobby): dùng **XPlore palette** riêng, mỗi hue có dải shade từ sáng đến tối.
- Component có style game hoá được dựng riêng trong file XPlore với prefix `xplore/` (`background`, `navbar`, `dialog-header`, `list-row`, `badge`, `button`, `toast`, `progress`, `zone/*`, `icon/*`…). Component TM không hợp style thì thay bằng bản XPlore.

---

## Lịch sử phiên bản

| Version | Thời gian | Nội dung |
|---|---|---|
| **v1** | 06/2024 | HRM tiêu chuẩn |
| **v2** | 11/2026 → nay | Game hoá: Quest, Boon, XP, Office Lobby |

> Version tăng sau mỗi đợt làm việc.

---

## Roadmap

- [x] Concept game hoá: Quest · Boon · XP · Promotion Gate
- [x] Office Lobby: zone, phần cố định, bookshelf
- [x] Desktop flows A–L (`office.ui`)
- [ ] Chốt danh sách item cho từng zone
- [ ] Màn hình quản lý cho Leader/Manager (gộp vào Lobby hay tách riêng theo role)
- [ ] Bản Mobile
- [ ] Modular hoá nhân vật (hiện đang dùng nhân vật cố định)
- [ ] Bổ sung research và trang Showcase

---

© 2026 Tommiez Nguyen
