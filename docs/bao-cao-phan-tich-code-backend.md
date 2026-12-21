# Báo cáo phân tích code Backend

**Dành cho người đọc không chuyên kỹ thuật**  
**Đồ án:** Website đặt sân thể thao trực tuyến và quản lý lịch sân  
**Sinh viên:** Hà Thế Hưng – 211211680 – CNTT5 K62  
**Ngày viết:** 21/12/2026

Bạn không cần biết lập trình để đọc tài liệu này. Mục tiêu là: đọc xong, bạn hiểu **hệ thống làm gì**, **code được xếp như thế nào**, và **khi khách đặt sân thì máy tính làm những bước nào**.

---

## 1. Dự án này là gì?

Đây là một **website đặt sân thể thao**. Thay vì gọi điện hỏi sân còn trống hay không, khách vào web để:

- Xem danh sách sân (bóng đá, cầu lông, tennis, pickleball…)
- Xem ngày nào, giờ nào còn trống
- Đặt sân, chọn trả tiền online (giả lập) hoặc trả tại sân
- Xem lại đơn đã đặt, hủy đơn nếu còn kịp

Người quản lý (Admin) vào khu vực riêng để:

- Thêm / sửa / ẩn sân, giá, tin tức, đối tác
- Duyệt đơn, xác nhận khách đã chơi xong
- Khóa tài khoản xấu
- Xem doanh thu

Website có **hai phần chạy cùng lúc**:

| Phần | Ví von | Việc nó làm |
|---|---|---|
| **Frontend** | Mặt tiền cửa hàng | Những gì bạn nhìn thấy: nút, form, lịch sân, trang đăng nhập |
| **Backend** | Nhà kho + sổ sách + người giữ luật | Nhận yêu cầu từ mặt tiền, kiểm tra đúng/sai, ghi vào sổ, trả kết quả |

Báo cáo này nói về **Backend** — phần “giữ luật và ghi sổ”. Frontend chỉ hiện thông tin; Backend mới quyết định đơn có được tạo hay không.

---

## 2. Một vài từ cần biết trước

Đọc các mục sau sẽ gặp những từ này. Hiểu theo nghĩa đời thường là đủ.

| Từ | Nghĩa trong dự án này |
|---|---|
| **Code / mã nguồn** | Các file chữ mà lập trình viên viết để máy làm việc. Nằm chủ yếu trong thư mục `backend`. |
| **Server / máy chủ** | Chương trình Backend đang chạy, chờ website gửi yêu cầu tới. |
| **API** | “Cửa giao tiếp”. Frontend không tự mở sổ sách; nó gửi yêu cầu tới một địa chỉ, ví dụ “cho tôi danh sách sân”, “tạo đơn đặt sân này”. |
| **Cơ sở dữ liệu (CSDL)** | Cuốn sổ điện tử. Mọi tài khoản, sân, giá, đơn đặt đều nằm đây. Dự án dùng **SQL Server**. |
| **Bảng** | Một trang trong cuốn sổ. Ví dụ bảng `Users` chứa tài khoản, bảng `Bookings` chứa đơn đặt. |
| **Đăng nhập / tài khoản** | Hệ thống biết bạn là ai. Có hai loại người: **Khách hàng** và **Admin**. |
| **CRUD** | Bốn việc cơ bản với dữ liệu: **T**ạo mới, **X**em, **S**ửa, **X**óa. Tiếng Anh: Create, Read, Update, Delete. |
| **Luồng nghiệp vụ** | Chuỗi bước đời thật, ví dụ: chọn sân → đặt → trả tiền → chơi → hoàn thành. |
| **Quy tắc (BR01–BR16)** | 16 luật của sân, ví dụ “một khung giờ chỉ một người đặt”, “giá do hệ thống tính, khách không tự điền”. |

---

## 3. Code Backend được xây như thế nào?

### 3.1. Ý tưởng chính: chia việc cho từng người

Nếu nhét hết vào một file, sau này rất khó sửa. Đồ án chia Backend thành **các tầng**, giống một cửa hàng có nhiều bộ phận:

```
Khách bấm nút trên website
        ↓
1. Cửa tiếp nhận     →  kiểm tra bạn đã đăng nhập chưa, dữ liệu gửi lên có hợp lệ không
        ↓
2. Người ghi yêu cầu →  nhận việc, chuyển cho bộ phận đúng
        ↓
3. Người giữ luật    →  hỏi: sân còn mở không? giờ này đã có người đặt chưa? giá bao nhiêu?
        ↓
4. Người thủ kho     →  đọc / ghi vào SQL Server
        ↓
Trả kết quả về website: thành công, hoặc báo lỗi bằng tiếng Việt
```

Tên kỹ thuật của 4 tầng (để khi mở thư mục bạn nhận ra):

| Tầng đời thường | Tên trong code | Thư mục |
|---|---|---|
| Cửa tiếp nhận | routes + middleware | `backend/src/API/` và `backend/src/middlewares/` |
| Người ghi yêu cầu | controller | `backend/src/API/<tên nhóm>/` |
| Người giữ luật | service | `backend/src/modules/<tên nhóm>/` |
| Người thủ kho | repository | cùng thư mục `modules` |

**Ví dụ:** khách bấm “Đặt sân”.

1. File `booking.routes.js` nhận yêu cầu “tạo đơn mới”, bắt buộc đã đăng nhập.
2. File `booking.controller.js` lấy thông tin khách vừa điền, giao cho bộ luật.
3. File `booking.service.js` kiểm tra sân, giờ, giá, rồi mới cho tạo đơn.
4. File `booking.repository.js` ghi một dòng mới vào bảng đơn đặt.

Mỗi nhóm việc (đăng nhập, sân, đơn đặt, tin tức…) có **bộ 4 file riêng**. Đó là cách code được tổ chức.

### 3.2. Bản đồ thư mục Backend (chỉ những chỗ quan trọng)

```
backend/
├── src/
│   ├── server.js          Bật máy chủ, kết nối sổ sách, chạy việc định kỳ
│   ├── app.js             Lắp các lớp bảo vệ rồi mở cửa API
│   ├── API/               Các “cửa” mà website gọi vào
│   ├── modules/           Luật nghiệp vụ + câu lệnh đọc/ghi sổ
│   ├── middlewares/       Bảo vệ: đăng nhập, phân quyền, kiểm tra dữ liệu
│   ├── config/            Cấu hình: địa chỉ CSDL, mật khẩu bí mật, thời gian giữ chỗ
│   ├── constants/         Các chữ cố định: Pending, Confirmed, Admin, Customer…
│   ├── utils/             Công cụ dùng chung: giờ Việt Nam, mã hóa mật khẩu…
│   └── jobs/              Việc tự chạy: hủy đơn online quá hạn chưa trả tiền
├── scripts/               Tạo sổ sách lần đầu, đổ dữ liệu mẫu
└── tests/                 Bài kiểm tra tự động
```

Ngoài Backend còn:

- `database/` — bản thiết kế cuốn sổ (các bảng) và dữ liệu mẫu
- `frontend/` — giao diện website
- `STRUCTURE.md` — bản mô tả kiến trúc của cả dự án

### 3.3. Khi máy chủ vừa bật lên

File `server.js` làm lần lượt:

1. Kết nối tới SQL Server. Không kết nối được thì dừng, không chạy nửa vời.
2. Mở cổng để website gọi vào (mặc định cổng 5000).
3. Bật một việc chạy **mỗi phút**: tìm đơn online quá hạn giữ chỗ rồi hủy, để giờ đó người khác đặt được.
4. Khi tắt máy chủ: dừng việc định kỳ, đóng kết nối sổ sách cho sạch.

File `app.js` lắp các lớp bảo vệ trước khi yêu cầu vào tới nghiệp vụ: chống một số kiểu tấn công web, chỉ cho website được phép gọi, giới hạn số lần gọi dồn dập, đọc dữ liệu gửi lên, phục vụ ảnh sân đã tải lên.

---

## 4. Cuốn sổ lưu những gì?

Backend không nhớ dữ liệu trong đầu. Mọi thứ nằm trong SQL Server. Các bảng chính:

| Bảng | Giống như | Lưu gì |
|---|---|---|
| `Users` | Sổ thành viên | Họ tên, email, mật khẩu đã mã hóa, vai trò, còn hoạt động hay bị khóa |
| `RefreshTokens` | Vé gửi xe | Phiên đăng nhập dài ngày (đã mã hóa, không lưu vé gốc) |
| `FieldTypes` | Mục lục loại sân | Bóng đá, cầu lông… |
| `Fields` | Danh sách sân | Tên, địa chỉ, ảnh, đang mở / bảo trì / ngừng |
| `TimeSlots` | Khung giờ theo loại sân | Ví dụ cầu lông: 17:00–18:00, 18:00–19:00 |
| `Prices` | Bảng giá | Giá của từng sân, từng khung giờ, ngày thường hoặc cuối tuần |
| `FieldClosures` | Lịch nghỉ | Ngày sân đóng cửa / bảo trì |
| `Bookings` | Sổ đơn đặt | Ai đặt, sân nào, ngày giờ nào, tiền, trạng thái, đã trả tiền chưa |
| `NewsPosts` | Tin tức | Bài viết nháp hoặc đã đăng |
| `PartnerItems` | Đối tác | Thẻ đối tác hiện trên trang khách |

**Luật quan trọng nhất nằm ngay trong cuốn sổ:**  
một sân + một khung giờ + một ngày **chỉ được có một đơn chưa hủy**.  
Dù hai khách bấm đặt cùng một lúc, sổ sách vẫn chỉ nhận một người. Người còn lại nhận thông báo “Khung giờ này đã được đặt”.

---

## 5. Ai được làm gì?

Hệ thống có hai vai trò. Code kiểm tra vai trò **trước** khi cho làm việc.

| Việc | Khách chưa đăng nhập | Khách đã đăng nhập | Admin |
|---|---|---|---|
| Xem sân, lịch, giá, tin tức | Được | Được | Được |
| Đăng ký / đăng nhập | Được | — | — |
| Đặt sân, trả tiền, hủy đơn của mình | Không | Được | Có thể (vì đã đăng nhập) |
| Thêm/sửa/xóa sân, giá, tin | Không | Không | Được |
| Duyệt đơn, xem doanh thu, khóa tài khoản | Không | Không | Được |

Cách hệ thống nhận ra bạn:

1. Đăng nhập đúng → máy chủ đưa một **thẻ ngắn hạn** (khoảng 15 phút) và một **vé dài hạn** (vài ngày, cất trong cookie trình duyệt).
2. Mỗi lần làm việc cần tài khoản, website gửi kèm thẻ ngắn hạn.
3. Thẻ hết hạn thì website dùng vé dài hạn để xin thẻ mới, bạn không phải gõ lại mật khẩu.
4. Đăng xuất thì vé dài hạn bị hủy.

Mật khẩu **không lưu dạng chữ thường**. Hệ thống chỉ lưu bản đã băm (bcrypt). Khi đăng nhập, nó băm mật khẩu bạn gõ rồi so với bản đã lưu.

---

## 6. CRUD là gì trong dự án này?

CRUD nghĩa là vòng đời của một loại dữ liệu: tạo, xem, sửa, xóa.  
Với đồ án này, **Admin** là người làm CRUD danh mục. **Khách** chủ yếu xem, và tạo đơn đặt.

Dưới đây giải thích từng nhóm, theo đúng những gì code đang làm.

### 6.1. Loại sân (bóng đá, cầu lông…)

- **Xem:** ai cũng xem được danh sách loại sân.
- **Tạo / sửa / xóa:** chỉ Admin.
- Không cho trùng tên loại sân.
- Không cho xóa nếu vẫn còn sân thuộc loại đó. Khi ấy Admin nên **tắt hoạt động** loại sân, thay vì xóa hẳn.

File chính: `modules/fieldTypes/fieldType.service.js`.

### 6.2. Sân

- **Xem danh sách:** khách chỉ thấy sân đang mở. Có thể tìm theo tên, địa chỉ, loại sân, ngày + khung giờ còn trống, khoảng giá.
- **Xem một sân:** biết mã sân thì xem được thông tin sân đó.
- **Tạo / sửa:** Admin điền tên, địa chỉ, loại sân, trạng thái; có thể tải ảnh.
- **Xóa:** nếu sân còn đơn chưa hủy thì hệ thống từ chối, bảo Admin chuyển sân sang “ngừng hoạt động”.

Trạng thái sân:

- `Active` — đang cho đặt
- `Maintenance` — bảo trì
- `Inactive` — ngừng, khách không thấy trên danh sách đặt

File chính: `modules/fields/field.service.js`.

### 6.3. Khung giờ

Khung giờ gắn với **loại sân**, không gắn từng sân. Mọi sân cầu lông dùng chung các khung giờ cầu lông.

- Hai khung giờ cùng loại **không được chồng lên nhau**. 17:00–18:00 và 18:00–19:00 thì được, vì chúng nối đuôi nhau.
- Nếu khung giờ đã có đơn trong tương lai, Admin **không được đổi giờ** của khung đó.
- Không xóa khung giờ khi còn đơn tương lai.

File chính: `modules/timeSlots/timeSlot.service.js`.  
Giao diện Admin để sửa khung giờ chưa làm; dữ liệu khung giờ hiện lấy từ dữ liệu mẫu. Phần Backend thì đã có đủ chức năng.

### 6.4. Bảng giá

Giá không phải một con số cho cả sân. Giá phụ thuộc **3 thứ**:

1. Sân nào  
2. Khung giờ nào  
3. Ngày thường hay cuối tuần (thứ Bảy, Chủ nhật tính cuối tuần)

Khách **không được tự gửi giá lên**. Lúc đặt, Backend tự tra bảng giá rồi ghi số tiền vào đơn.

Nếu một khung giờ chưa có giá, hệ thống **không cho đặt**.

Admin cập nhật giá bằng cách gửi cả bảng giá mới của sân đó.

File chính: `modules/prices/price.service.js`.

### 6.5. Ngày sân nghỉ

Admin đánh dấu “ngày này sân đóng”. Khách xem lịch sẽ thấy không đặt được. Lúc tạo đơn, Backend cũng kiểm tra lại.

File chính: `modules/fieldClosures/fieldClosure.service.js`.

### 6.6. Tài khoản người dùng

Đây không phải CRUD đủ bốn việc.

- Khách tự **đăng ký** → hệ thống tạo tài khoản Khách hàng.
- Khách **sửa hồ sơ** của mình, **đổi mật khẩu**.
- Admin **xem danh sách**, tìm theo tên/email, **khóa hoặc mở** tài khoản.
- Không có chức năng Admin tạo user mới trên API, và không có chức năng xóa user. Tài khoản Admin được tạo lúc đổ dữ liệu mẫu.

File chính: `modules/users/user.service.js` và `modules/auth/auth.service.js`.

### 6.7. Tin tức và đối tác

Giống bảng tin của cửa hàng:

- Khách xem bài đã đăng / đối tác đang hiện.
- Admin thêm, sửa, xóa, chuyển bài từ nháp sang đăng.

File chính: `modules/newsPosts/`, `modules/partnerItems/`.

### 6.8. Tóm tắt CRUD

| Thứ cần quản lý | Ai xem | Ai thêm/sửa/xóa | Xóa hẳn được không? |
|---|---|---|---|
| Loại sân | Mọi người | Admin | Chỉ khi không còn sân dùng loại đó |
| Sân | Mọi người (khách thấy sân đang mở) | Admin | Chỉ khi không còn đơn chưa hủy |
| Khung giờ | Mọi người | Admin | Chỉ khi không còn đơn tương lai |
| Giá | Mọi người | Admin (thay cả bảng giá) | Nằm trong lần thay bảng giá |
| Ngày nghỉ | Admin | Admin | Được xóa ngày nghỉ |
| Tài khoản | Chủ tài khoản / Admin | Khách sửa mình; Admin khóa/mở | Không xóa |
| Đơn đặt | Chủ đơn / Admin | Khách tạo, hủy; Admin duyệt | Admin có thể xóa (cần mật khẩu Admin) |
| Tin tức, đối tác | Mọi người | Admin | Được xóa |

---

## 7. Các luồng nghiệp vụ chính — kể theo câu chuyện

### 7.1. Câu chuyện đăng ký và đăng nhập

1. Khách điền họ tên, email, mật khẩu, số điện thoại.
2. Backend kiểm tra dữ liệu có đủ, email đúng dạng, mật khẩu đủ mạnh.
3. Nếu email đã có người dùng → báo “Email đã được sử dụng”.
4. Nếu chưa có → tạo tài khoản Khách hàng, mã hóa mật khẩu, cho đăng nhập luôn.
5. Lần sau đăng nhập: sai email hoặc sai mật khẩu thì báo chung một câu, không nói rõ sai cái nào (để người lạ khó dò email).
6. Tài khoản bị Admin khóa thì không đăng nhập được.

### 7.2. Câu chuyện tìm sân và xem lịch

1. Khách mở trang tìm sân. Website hỏi Backend danh sách sân đang mở.
2. Khách chọn loại sân + ngày + khung giờ. Backend chỉ trả những sân **còn trống đúng giờ đó**, chưa đóng cửa, đã có giá.
3. Khách mở lịch một sân trong một ngày. Backend tô từng ô giờ:
   - Còn trống
   - Đã có người đặt
   - Đã qua giờ
   - Sân bảo trì hoặc ngày nghỉ

Lịch chỉ để **xem**. Quyết định đặt được hay không vẫn do bước tạo đơn kiểm tra lại.

File chính: `modules/schedule/schedule.service.js`.

### 7.3. Câu chuyện đặt sân — luồng quan trọng nhất

Đây là trái tim của đồ án. File chính: `modules/bookings/booking.service.js`.

Khách đã đăng nhập, chọn sân, ngày, giờ, điền tên người chơi, số điện thoại, chọn cách trả tiền.

Backend làm lần lượt:

1. **Bạn đã giữ quá nhiều đơn chưa trả tiền chưa?** Mỗi khách chỉ được giữ tối đa một số đơn chưa thanh toán (mặc định 3). Vượt thì từ chối.
2. **Ngày đặt có hợp lệ không?** Chỉ từ hôm nay đến tối đa 30 ngày tới (số ngày lấy từ cấu hình).
3. **Sân còn mở không?** Sân bảo trì hoặc ngừng thì không đặt được.
4. **Loại sân và khung giờ còn dùng không?** Khung giờ phải đúng loại của sân đó.
5. **Giờ này đã bắt đầu chưa?** Không đặt giờ đã qua, tính theo giờ Việt Nam.
6. **Ngày đó sân có nghỉ không?**
7. **Đã có giá chưa?** Chưa có giá thì không đặt.
8. **Tự tính tiền** theo bảng giá. Khách không sửa được số tiền.
9. **Ghi đơn mới** với trạng thái “Chờ xử lý”, chưa thanh toán.
10. Nếu chọn trả online: hệ thống **giữ chỗ khoảng 15 phút**. Hết 15 phút chưa trả, việc chạy mỗi phút sẽ hủy đơn, giờ đó mở lại cho người khác.
11. Nếu chọn trả tại sân: không đếm ngược 15 phút; chờ Admin xác nhận.

Nếu đúng lúc đó có người khác vừa đặt cùng sân, cùng giờ, cùng ngày: sổ sách từ chối đơn thứ hai.

Kết quả với khách: nhận được mã đơn, ví dụ dạng `BK20261221xxxx`.

### 7.4. Câu chuyện thanh toán online (giả lập)

Đồ án **không nối ngân hàng thật**. “Thanh toán online” nghĩa là khách bấm xác nhận trên trang thanh toán, Backend coi như đã trả tiền.

Điều kiện:

- Đúng chủ đơn (hoặc Admin)
- Đơn chọn trả online
- Đơn vẫn đang chờ, chưa trả
- Chưa hết thời gian giữ chỗ

Nếu đủ điều kiện: đơn chuyển sang **Đã xác nhận** + **Đã thanh toán**.

Nếu hết giờ giữ chỗ rồi mới bấm: hệ thống từ chối.

### 7.5. Câu chuyện trả tiền tại sân

1. Khách đặt, đơn ở trạng thái chờ, chưa thanh toán.
2. Admin xác nhận đơn → **Đã xác nhận**.
3. Khách đến chơi. Sau giờ bắt đầu, Admin đánh dấu **Hoàn thành**. Lúc này nếu chưa ghi nhận tiền, hệ thống tự chuyển thành **Đã thanh toán**.

### 7.6. Câu chuyện hủy đơn

Khách chỉ hủy được **đơn của mình**, và chỉ khi:

- Đơn đang chờ hoặc đã xác nhận (chưa hoàn thành, chưa hủy)
- Còn đủ thời gian trước giờ chơi (mặc định ít nhất 60 phút)

Hủy xong:

- Giờ đó trống lại, người khác đặt được
- Nếu đã trả tiền thì trạng thái tiền chuyển thành **Đã hoàn**

Admin hủy đơn bằng chức năng đổi trạng thái, không dùng nút hủy của khách.

### 7.7. Câu chuyện Admin xử lý đơn

Đơn đi theo một chiều, không nhảy lung tung:

```
Chờ xử lý  →  Đã xác nhận  →  Hoàn thành
     ↓              ↓
   Đã hủy  ←────── Đã hủy
```

- Từ **Chờ xử lý**: Admin được xác nhận hoặc hủy.
- Từ **Đã xác nhận**: Admin được hoàn thành hoặc hủy.
- **Hoàn thành** và **Đã hủy** là điểm cuối, không đổi tiếp.

Nếu hai người cùng sửa một đơn một lúc, người sau sẽ bị báo trạng thái đã thay đổi, cần tải lại. Cách này tránh ghi đè nhầm.

### 7.8. Câu chuyện hết hạn giữ chỗ

Mỗi phút, máy chủ tự hỏi: “Có đơn online nào quá 15 phút mà chưa trả tiền không?”  
Có thì hủy các đơn đó, ghi lý do “Hết hạn giữ chỗ thanh toán trực tuyến”.

Nếu tắt máy chủ Backend, việc này tạm dừng. Đơn quá hạn vẫn chiếm chỗ đến khi máy chủ chạy lại.

File: `jobs/expirePendingBookings.js`.

### 7.9. Câu chuyện xem doanh thu

Chỉ Admin xem được.

- Tổng số đơn (không tính đơn hủy), số đơn hủy, số đơn đang chờ, tổng tiền.
- Doanh thu theo ngày hoặc theo tháng.
- Sân nào đông khách, sân nào thu nhiều tiền.

**Doanh thu chỉ cộng đơn đã thanh toán.** Đơn hủy không tính vào số đơn chính, nhưng được đếm riêng.

File chính: `modules/stats/`.

---

## 8. 16 luật của sân, nói bằng lời thường

Đồ án đặt sẵn 16 luật. Backend là nơi kiểm tra cuối cùng. Dù giao diện có quên ẩn nút, Backend vẫn từ chối nếu sai luật.

| Luật | Nói dễ hiểu | Code có làm không? |
|---|---|---|
| BR01 | Khung giờ theo loại sân | Có |
| BR02 | Khung giờ không chồng nhau; không đổi giờ khi còn đơn tương lai | Có |
| BR03 | Giá theo sân + giờ + ngày thường/cuối tuần; thiếu giá không đặt | Có |
| BR04 | Không xóa dữ liệu đang được đơn dùng; nên chuyển sang ngừng hoạt động | Phần lớn có. Xem mục 9 |
| BR05 | Chỉ đặt từ hôm nay đến hạn cho trước; không đặt giờ đã bắt đầu | Có |
| BR06 | Sân mở, loại sân và khung giờ còn dùng, ngày đó sân không nghỉ | Có |
| BR07 | Một giờ một sân một ngày chỉ một đơn chưa hủy | Có, và đây là điểm làm chắc nhất |
| BR08 | Tiền do hệ thống tính | Có |
| BR09 | Giới hạn số đơn chưa trả tiền mỗi khách | Có |
| BR10 | Online: giữ chỗ, trả tiền thì xác nhận; hết hạn thì hủy | Có |
| BR11 | Trả tại sân: Admin xác nhận, chơi xong thì hoàn thành và ghi đã thu tiền | Có |
| BR12 | Khách hủy đơn mình, đúng hạn; đã trả thì hoàn tiền | Có |
| BR13 | Admin đổi trạng thái theo đúng chiều; chỉ hoàn thành khi đã tới giờ chơi | Đổi trạng thái đúng chiều: có. Kiểm tra “đã tới giờ chơi”: **chưa có** |
| BR14 | Đổi trạng thái phải chắc đơn vẫn đang ở trạng thái cũ | Có |
| BR15 | Doanh thu = tiền các đơn đã thanh toán | Có |
| BR16 | Số đơn không tính hủy; kỳ không có số liệu vẫn hiện 0 | Đếm đơn: có. Hiện số 0 cho ngày trống: **API chưa tự điền** |

---

## 9. Code đang làm tốt chỗ nào, còn chỗ nào cần biết?

### 9.1. Những chỗ làm chắc

- Chia việc rõ: giao diện không tự ghi sổ; mọi quyết định quan trọng nằm ở Backend.
- Chống hai người đặt trùng một giờ: sổ sách khóa lại, không chỉ “nhìn rồi mới ghi”. Đồ án còn có bài kiểm tra tự động cho tình huống hai người bấm cùng lúc.
- Giá và điều kiện đặt do máy chủ quyết định.
- Mật khẩu được mã hóa; khách không xem được đơn người khác.
- Thông báo lỗi trả về bằng tiếng Việt.
- Giờ giấc tính theo Việt Nam, không lấy giờ máy chủ nước ngoài.

### 9.2. Những chỗ nên biết khi bảo vệ hoặc dùng thật

Viết bằng lời thường, không cần sửa ngay nếu chỉ để hiểu hệ thống:

1. **Hoàn thành đơn quá sớm.** Luật nói chỉ đánh dấu “đã chơi xong” khi giờ chơi đã bắt đầu. Code hiện cho Admin hoàn thành cả đơn của ngày mai.
2. **Sửa bảng giá chưa “làm một lần cho xong”.** Nếu giữa chừng bị lỗi, sân có thể mất một phần giá, khách sẽ không đặt được khung giờ đó.
3. **Xóa sân có thể xóa luôn lịch sử đơn đã hủy.** Đơn chưa hủy thì hệ thống không cho xóa sân; đơn đã hủy thì bị xóa theo.
4. **Admin xóa hẳn một đơn** (sau khi nhập mật khẩu). Số liệu thống kê sẽ mất đơn đó.
5. **Tin nháp có thể bị xem nếu gọi thẳng vào hệ thống**, dù trang web khách chỉ hiện bài đã đăng.
6. **Khóa tài khoản chưa cắt ngay lập tức.** Người vừa bị khóa có thể còn dùng được trong khoảng thời gian thẻ ngắn hạn chưa hết (khoảng 15 phút).
7. **Doanh thu theo ngày:** ngày không có đơn đã thanh toán thì API không tự thêm dòng số 0. Trang thống kê có thể tự điền, nhưng cửa API thì chưa.

Những điểm này không làm hệ thống “không chạy được”. Chúng là chỗ luật trên giấy và code chưa khớp hết 100%.

---

## 10. Muốn mở code ra xem thì bắt đầu từ đâu?

Bạn không cần đọc hết. Mở lần lượt các file sau là đủ để hình dung “code xây như thế nào”:

| Bước | Mở file này | Để hiểu |
|---|---|---|
| 1 | `backend/src/server.js` | Máy chủ bật lên làm gì |
| 2 | `backend/src/API/index.js` | Có những cửa API nào |
| 3 | `backend/src/modules/auth/auth.service.js` | Đăng ký, đăng nhập |
| 4 | `backend/src/modules/fields/field.service.js` | Quản lý và tìm sân |
| 5 | `backend/src/modules/schedule/schedule.service.js` | Lịch trống / đã đặt |
| 6 | `backend/src/modules/bookings/booking.service.js` | Đặt, trả tiền, hủy, Admin duyệt |
| 7 | `database/migrations/001_init_schema.sql` | Cuốn sổ được thiết kế ra sao |
| 8 | `backend/src/jobs/expirePendingBookings.js` | Tự hủy đơn quá hạn |
| 9 | `backend/src/modules/stats/stats.service.js` | Doanh thu |

Khi mở một file `*.service.js`, hãy tìm các câu thông báo tiếng Việt. Đó thường là chỗ hệ thống đang giữ luật: “Khung giờ này đã được đặt”, “Sân đóng cửa trong ngày này”…

---

## 11. Kết luận ngắn

Website đặt sân được xây theo mô hình quen thuộc: **giao diện để xem và bấm**, **Backend để giữ luật và ghi sổ**, **SQL Server để lưu**.

Code Backend được chia theo từng việc (đăng nhập, sân, lịch, đơn đặt, thống kê…). Mỗi việc đi qua bốn bước: nhận yêu cầu → kiểm tra luật → đọc/ghi sổ → trả kết quả.

Luồng quan trọng nhất là **đặt sân**: hệ thống kiểm tra ngày giờ, sân còn mở, đã có giá, khách chưa giữ quá nhiều đơn, rồi mới ghi đơn. Nếu hai người đặt trùng, sổ sách chỉ nhận một người.

CRUD trong đồ án chủ yếu dành cho Admin: quản lý loại sân, sân, khung giờ, giá, ngày nghỉ, tin tức, đối tác, khóa tài khoản. Khách thì xem, đặt, trả tiền, hủy đơn của mình.

Đọc báo cáo này, bạn có thể kể lại được hệ thống vận hành ra sao mà không cần đi vào từng dòng lệnh. Khi cần đối chiếu code, dùng bảng ở mục 10.

---

*Tài liệu viết lại ngày 21/12/2026 theo hướng dễ đọc cho người không chuyên. Nội dung dựa trên mã nguồn Backend hiện có của đồ án.*
