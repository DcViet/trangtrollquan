# Trạng Troll Quan — phiêu lưu chơi khăm (Godot 4.7)

**Chơi ngay trên trình duyệt:** https://dcviet.github.io/trangtrollquan/

Thể loại chơi khăm (prank), nhưng **không lẻn vào nhà**: mỗi màn là một vùng đất mở. Quỳnh đi khắp nơi nhặt nguyên liệu, giúp dân, tìm đồ ẩn, đặt bẫy **ngoài đường** trên lộ trình của kẻ hống hách, rồi lẩn vào bụi tre xem hắn dính bẫy.

## Menu, nhân vật, cài đặt (bố cục mobile ngang)

- **Menu chính:** thanh trên (chân dung, tên, cấp 3 chỉ số, tổng sao), cột nút trái *Nhân vật* / *Cài đặt*, nút **CHƠI** lớn góc phải dưới.
- **Nhân vật:** khung xem trước Quỳnh bên trái, 4 tab bên phải:
  - *Trang phục*: 7 màu áo, mở dần theo sao / huy hiệu / cấp Mưu mẹo; bấm **Mặc** là Quỳnh trong trận đổi màu áo.
  - *Huy hiệu*: 7 huy hiệu trong trận, tích luỹ qua mọi ván (không mất khi chơi lại).
  - *Huy chương*: 6 thành tích cả hành trình (thắng màn đầu, đi hết 4 màn, đủ 12 sao, 50 bẫy, 10 lần đối thắng, 8 nhiệm vụ).
  - *Chỉ số*: thanh XP, tổng kết, túi mang theo.
- **Cài đặt:** nhạc / âm thanh (lưu sẵn, chưa có âm), điều khiển cảm ứng (tự động / luôn bật / luôn tắt), cỡ joystick & nút, toàn màn hình, xoá tiến độ (có xác nhận).
- **Tạm dừng** trong trận: nút ❚❚ trên cùng hoặc ESC → tiếp tục / cài đặt / về bản đồ. ESC ở bản đồ về menu.
- Bộ dựng UI dùng chung ở `scripts/ui_kit.gd` (khung, nút, chữ, thanh, slider theo bộ ảnh `ui/`).

## Hành trình

Bấm **CHƠI** → **bản đồ vùng** → chọn màn. Thắng màn nào mở màn sau; tiến độ và số sao tự lưu (`user://progress.cfg`).

| Màn | Nơi | Phản diện | Điểm riêng |
|---|---|---|---|
| 1 | Làng quê | Quan Tri phủ | Màn học: dây vấp, ổ giun, mồi thơm. Nhiệm vụ mở thêm bẫy chim, lờ cua |
| 2 | Chợ huyện | Phú ông | Chậm, kém mắt nhưng **tham**: mồi thơm dụ được từ xa gấp đôi. Kênh cắt ngang phố, chợ giữa trung tâm |
| 3 | Phủ quan Huyện | Quan Huyện + **Lính lệ** | Quan nhanh, tinh mắt; lính lệ đi tuần quanh sân phủ, không ăn mồi |
| 4 | Kinh thành | Chúa + Lính lệ | Chúa **kén ăn**: bỏ qua mồi thơm, chỉ mắc **mầm đá** (giai thoại *Thiết chúa Đại phong*) |

Mỗi màn: **cốt truyện mở đầu / kết thúc** (thẻ truyện + hộp thoại), **2 dân làng giao nhiệm vụ** (dấu "!" trên đầu, tới gần bấm **E**), **3 đồ ẩn** (thấp thoáng trong bụi tre, sau nhà, góc khuất). Sao mỗi màn: ★ thắng · ★ xong mọi nhiệm vụ · ★ tìm đủ đồ ẩn.

## Hồ sơ Trạng (lớp RPG nhẹ)

Quỳnh không có máu hay sức mạnh — sức mạnh của Trạng là trí. Ba chỉ số lên cấp theo cách chơi, **giữ qua các màn** và tự lưu (`user://profile.cfg`):

| Chỉ số | Lên XP khi | Mỗi cấp được |
|---|---|---|
| **Mưu mẹo** | bẫy trúng quan (+6, ngã nước +6, liên hoàn +3/bậc) | +8 % độ tức của bẫy; từ cấp 3 thêm 1 bẫy đặt cùng lúc |
| **Chữ nghĩa** | đối thắng (+12, câu xỏ quan +6) | +1 giây đối đáp, đối thắng quan tức thêm 25 % |
| **Tiếng tăm** | xong nhiệm vụ (+20), tìm đồ ẩn (+5), thắng màn (+15) | dân cho thêm thóc, nguyên liệu mọc nhanh 8 %; **nhưng** quan nghi nhanh hơn 6 % (nổi tiếng thì khó lẩn) |

Cấp tối đa 6 (XP cần: 30 / 70 / 130 / 220 / 340). **Túi nguyên liệu** mang theo sang màn sau (tối đa 9 mỗi loại), cộng thêm gói nguyên liệu đầu màn. Hồ sơ hiện ở góc trái khi chơi (thanh XP) và ở bản đồ vùng. Cân bằng: sửa `scripts/profile.gd`.

Cốt truyện viết mới, phỏng theo tinh thần giai thoại Trạng Quỳnh dân gian — không dùng nhân vật hay tình tiết của truyện tranh có bản quyền.

## Chạy

Mở Godot → *Import* → chọn `trangtrollquan/project.godot` → **F5**. Hoặc:

```powershell
godot --path E:\dcv-game\trangtrollquan
```

## Cách chơi

| Việc | Thao tác |
|---|---|
| Đi | WASD / mũi tên (đi tự do, trượt dọc tường), hoặc nhấp / chạm lên bản đồ để tự tìm đường |
| Nhặt nguyên liệu | Đi ngang qua điểm lấp lánh (tre, mây, thóc, giun — mọc lại sau 22 giây) |
| Chọn bẫy | Phím 1–6 hoặc bấm ô bẫy (mỗi màn mở các loại khác nhau) |
| Đặt bẫy | Space / nút **ĐẶT BẪY** — đặt ngay chỗ Quỳnh đang đứng (E cũng đặt bẫy khi không đứng cạnh ai) |
| Cảm ứng (kiểu ARPG mobile) | **Joystick ảo** góc trái để đi. **Vòng kỹ năng** góc phải: mỗi bẫy là một nút tròn xếp cung, **bấm là đặt ngay** tại chân Quỳnh (hồi chiêu 1,6 giây mỗi loại, mờ khi thiếu đồ); nút chính to = nói chuyện khi đứng gần dân làng, còn lại là đặt lại bẫy vừa dùng. Camera gần hơn, HUD gọn. Tự bật khi chạm màn hình; phím **J** bật/tắt để thử trên máy tính |
| Nói chuyện | Đứng gần dân làng bấm **E**, hoặc nhấp vào người đó. Space / nhấp để qua lời thoại |
| Nấp | Đứng trong bụi tre: quan không thấy (trừ khi đứng sát bên) |

**Thắng:** phản diện bực mình 100 % trước khi trời tối (6–7 phút tuỳ màn). **Thua:** mất hết 3 mạng (bị bắt mà đối hỏng), hoặc hết giờ.

### Bẫy

| Bẫy | Nguyên liệu | Hiệu ứng |
|---|---|---|
| Dây vấp | 1 mây, 1 tre | Quan ngã. Đặt sát mép nước (trên cầu, bến) → ngã tõm xuống nước, ướt sũng, đi chậm |
| Ổ giun | 2 giun | Giun bò vào áo, quan nhảy loạn 3 giây |
| Lờ cua | 2 tre, 1 giun | Cua kẹp chân, quan nhảy lò cò lung tung — có thể dẫm thêm bẫy khác |
| Bẫy chim | 1 tre, 1 thóc | Bầy chim vây, quan chạy tán loạn — cũng có thể dẫm thêm bẫy |
| Mồi thơm | 2 thóc | Dụ quan (trong 9 ô) rời đường tuần tra tới chỗ mồi → dụ vào bẫy khác |
| Mầm đá | 2 tre, 1 thóc | Nồi ninh đá đỏ lửa — lời mời quan tới ăn "mầm đá" (xem dưới) |

- Dính bẫy liên tiếp trong 8 giây được tính **liên hoàn** (×1.5, ×2… tối đa ×3).
- Quan nhìn thấy lúc đang đặt → bẫy bị **lộ** (dấu đỏ), quan đi qua sẽ dẹp bỏ, nghi ngờ tăng mạnh.
- Vùng quạt vàng trên mặt đất là tầm nhìn của quan; đỏ dần khi quan nghi ngờ. Nghi ngờ đầy → quan đuổi bắt.
- Ngay sau khi dính bẫy, quan ngó quanh mọi hướng: đứng gần mà không nấp là bị nghi.
- Dân làng đi lại (màn 1, 2) dẫm phải bẫy thì phí bẫy và mách quan. Gặp Quỳnh, thỉnh thoảng cho nắm thóc.
- Lính lệ (màn 3, 4) cũng bắt người và dính bẫy, nhưng dính bẫy không làm quan tức; đối đáp thắng lính cũng không.

### Mời quan ăn mầm đá

Lấy từ giai thoại *Thiết chúa Đại phong*: Quỳnh mời chúa ăn món "mầm đá", bắt chờ đói cả ngày, rốt cuộc dọn ra hũ tương ghi chữ "Đại phong" (gió lớn → đổ chùa → tượng lo → **lọ tương**).

- Đặt nồi mầm đá ở đâu cũng được: quan **bỏ tuần tra** (đang bận thì xong việc mới tới) đến ngồi chờ.
- Chờ 14 giây, quan đói sốt ruột **đi đi lại lại quanh nồi** → gài bẫy vòng quanh nồi cho quan dẫm. Bẫy dính lúc đang đói tức thêm 20 %. Dính bẫy xong quan vẫn quay lại chờ tiếp.
- Đang đói, mắt dán vào nồi: quan **nhìn kém hẳn** (tầm nhìn còn ~55 %, góc hẹp hơn) — lúc tốt để lẻn tới gài thêm.
- Hết giờ chờ: quan mở nồi, đọc ra "Đại phong" = lọ tương → tức thêm 10 %. Quỳnh đứng gần trong tầm mắt lúc đó là bị nghi ngay.
- Mỗi lúc chỉ một nồi; bị lừa xong phải đợi 75 giây mới mời lại được.

### Đối đáp khi bị bắt

Bị quan tóm chưa phải là thua: quan đọc vế đầu một câu tục ngữ / ca dao / câu đối dân gian và thách Quỳnh đối. Chọn vế sau (bấm hoặc phím 1–3) trước khi hết giờ:

- **Đối đúng:** quan cứng họng phải tha, đứng ấp úng 3 giây rồi bỏ đi, còn **tức thêm** (câu xỏ quan như *Cướp đêm là giặc...* làm quan tức nhiều hơn). Quỳnh được miễn bắt 3,5 giây để chuồn.
- **Đối sai / hết giờ:** mất một mạng như cũ.
- Mỗi lần bị bắt sau, quan đếm nhanh hơn (10 → 8 → 6 → 5 giây). Mỗi câu chỉ ra một lần trong một ván.

Thêm câu mới: sửa `scripts/duel_data.gd` (vế quan đọc, vế đúng, hai vế sai, độ tức, câu quan nói khi thua).

### Huy hiệu
Ướt như chuột lột · Liên hoàn kế (3 bẫy liền) · Tham thì thâm (dụ mồi rồi dính bẫy) · Thiết chúa Đại phong (dính 2 bẫy lúc chờ mầm đá) · Mũ cánh chuồn bay (bẫy chim) · Biến vào bụi tre (cắt đuôi khi nấp) · Trạng thoát thân (thắng mà không mất mạng).

## Cấu trúc

```
scenes/main.tscn          scene chính
scenes/levels/level_N.tscn BẢN ĐỒ 4 MÀN — mở và sửa trực tiếp trong editor
scenes/village_tiles.tres bộ ô isometric (cỏ, đường, nước, cầu, ruộng)
shaders/terrain.gdshader  vẽ mặt đất: hoà trộn mép cỏ/đường/nước, bờ ruộng, nước gợn, bóng mây
scripts/village.gd        dựng màn lúc chạy: mặt đất, va chạm nước, navmesh, tầm nhìn, gom NPC/đồ ẩn/lộ trình
scripts/profile.gd        HỒ SƠ TRẠNG: 3 chỉ số, XP, túi mang theo, trang phục, huy hiệu tích luỹ, huy chương, cài đặt
scripts/menu.gd           menu chính, màn Nhân vật (4 tab), Cài đặt, Tạm dừng
scripts/ui_kit.gd         bộ dựng giao diện dùng chung
scripts/levels.gd         DỮ LIỆU HÀNH TRÌNH: 4 màn, cốt truyện, phản diện, nhiệm vụ, đồ ẩn, bẫy được dùng
scripts/quest_npc.gd      dân làng giao nhiệm vụ (kéo thả được)
scripts/secret.gd         đồ ẩn (kéo thả được)
scripts/prop.gd           vật thể kéo thả (nhà, cây, bụi tre...): ảnh + va chạm + bóng đổ tự dựng
scripts/gather_spot.gd    điểm nhặt nguyên liệu (kéo thả được)
scripts/actor.gd          nhân vật CharacterBody2D: đi tự do có quán tính, tìm đường NavigationAgent2D
scripts/quan.gd           AI quan / phú ông / chúa / lính lệ: tuần tra, bị dụ, dính bẫy, nghi ngờ, đuổi bắt
scripts/player.gd         Quỳnh
scripts/villager.gd       dân làng đi lại
scripts/trap.gd           định nghĩa 6 loại bẫy (tên, nguyên liệu, độ bực) + vẽ nồi mầm đá
scripts/duel_data.gd      bộ câu đối đáp khi bị bắt (16 câu tục ngữ, ca dao, câu đối dân gian)
scripts/main.gd           luồng game: chọn màn, hộp thoại, nhiệm vụ, bẫy, đối đáp, thắng/thua, lưu tiến độ
scripts/hud.gd            giao diện: HUD, hộp thoại, bản đồ chọn màn, đối đáp, màn kết, điều khiển cảm ứng
scripts/joystick.gd       joystick ảo (kiểu nổi: chạm đâu tâm cần ở đó)
scripts/skill_wheel.gd    vòng kỹ năng kiểu ARPG: nút tròn xếp cung, hồi chiêu, bấm là đặt
tools/layouts/level_N.gd  bố cục từng màn mô tả bằng đường cong (sông, đường, nhà, cây, lộ trình...)
tools/build_levels.gd     sinh level_N.tscn từ layouts (GHI ĐÈ bản đồ đã sửa tay!)
tools/play_test.gd        thử 14 nhóm tình huống tự động trên cả 4 màn
assets/                   chép từ Trang_Quynh_Bo_Asset (assets/ + bo_sung/)
```

## Sửa bản đồ trong editor

Mở `scenes/levels/level_N.tscn`:

| Node | Sửa gì |
|---|---|
| **Terrain** (TileMapLayer) | Tô ô cỏ / đường / nước / cầu / ruộng. Trong editor thấy ô vuông vức; lúc chạy shader tự làm mép loang tự nhiên. Ô *cầu* đi được, tự có lan can ở mép giáp nước |
| **Objects** | Kéo thả / nhân bản (Ctrl+D) các `Prop`; đổi `kind` trong Inspector (mansion, dinh, pagoda, house, tree, willow, bamboo...). Bụi tre (`bamboo`, `bamboo2`) là chỗ nấp. `GatherSpot`: đổi `res`. `QuestNpc`: `quest_id` trỏ tới `Levels.QUESTS`. `Secret`: `item` trỏ tới `Levels.ITEMS` |
| **PatrolRoute** | Marker2D quan đi lần lượt. Tên bắt đầu bằng `Stop` = quan dừng lại ngó nghiêng |
| **GuardRoute** | Lộ trình lính lệ (để trống = màn không có lính) |
| **VillagerSpots** | Chỗ dân làng lui tới (để trống = không có) |
| **PlayerStart / QuanStart / GuardStart** | Điểm xuất phát |

Thêm nhiệm vụ / sửa lời thoại / đổi phản diện: sửa `scripts/levels.gd`. Thêm màn mới: thêm một mục vào `Levels.LEVELS` + một scene bản đồ (tự vẽ, hoặc viết `tools/layouts/level_5.gd` rồi chạy `build_levels.gd -- 5`).

Va chạm, lưới tìm đường (navmesh) và chỗ nấp đều dựng lại tự động mỗi lần chạy — không cần bake tay.

Sau khi sửa, chạy thử tự động (có tình huống quan đi trọn vòng tuần tra không kẹt):

```powershell
godot --headless --fixed-fps 60 --path E:\dcv-game\trangtrollquan -s res://tools/play_test.gd
```

Chụp nhanh vài cảnh (bản đồ vùng, hộp thoại, toàn cảnh 4 màn) rồi tự thoát: `godot --path . -- --shot=<thư_mục>`.

## Việc tiếp theo

- Cho vài người chơi thử: 6 phút có quá dài/ngắn? Quan có quá tinh mắt? (chỉnh hằng số đầu `quan.gd`, `main.gd`).
- Âm thanh: tiếng "ùm", chim vỗ cánh, quan quát — ảnh hưởng lớn tới độ buồn cười.
- **Hình nhân vật:** Phú ông, quan Huyện, Chúa, lính lệ hiện dùng chung ảnh quan Tri phủ đổi màu áo; dân làng giao việc dùng chung ảnh bà Tú đổi màu. Nên vẽ bộ ảnh riêng (96×96, 4 hướng × 3 tư thế như bộ có sẵn) cho từng người.
- Thời tiết theo màn (mưa làm đường trơn, sương che tầm nhìn — đã có icon trong bộ asset).
- Điều khiển cảm ứng đã có joystick + nút; mới thử bằng giả lập trong trình duyệt, cần thử trên điện thoại thật.

## CI/CD (GitHub Actions)

| Luồng | Khi nào chạy | Làm gì |
|---|---|---|
| `ci-debug` (`.github/workflows/ci.yml`) | Mỗi lần đẩy lên `main`, mở PR, hoặc bấm chạy tay | Chạy `tools/play_test.gd` → xuất bản **debug** Windows / Linux / Web / Android (APK) → tải ở mục *Artifacts* của lượt chạy. Đẩy lên `main` thì cập nhật luôn bản phát hành thử **`debug-latest`** ở trang *Releases* |
| `release` (`.github/workflows/release.yml`) | Đẩy tag `v1.2.3`, hoặc bấm chạy tay và nhập phiên bản | Chạy test → xuất bản **release** → tạo GitHub Release `v1.2.3` kèm file tải về và ghi chú thay đổi tự sinh |

Phát hành bản mới:

```powershell
git tag v0.1.0
git push origin v0.1.0
```

**Android bản phát hành** cần khoá ký riêng, thêm vào *Settings → Secrets and variables → Actions*:

| Secret | Giá trị |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | file `.keystore` mã hoá base64 (`[Convert]::ToBase64String([IO.File]::ReadAllBytes("release.keystore"))`) |
| `ANDROID_KEYSTORE_USER` | alias của khoá |
| `ANDROID_KEYSTORE_PASSWORD` | mật khẩu |

Chưa có các secret này thì luồng phát hành vẫn chạy, chỉ bỏ qua Android. Bản debug tự tạo khoá debug mỗi lần, không cần secret. Cấu hình xuất bản nằm ở `export_presets.cfg` (sửa được trong Godot: *Project → Export*).

**Chơi online:** https://dcviet.github.io/trangtrollquan/ — bản Web debug mới nhất, tự cập nhật mỗi lần đẩy lên `main` (job `pages` trong `ci.yml`).
