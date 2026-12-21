# Bổ sung mục 3.7 – Mô tả từng bảng cơ sở dữ liệu

Dùng để chèn vào báo cáo, mục **3.7. Thiết kế cơ sở dữ liệu**.

Giữ nguyên các mục đã có: 3.7.1 Lựa chọn cơ sở dữ liệu, 3.7.2 Quy trình thiết kế và quy ước dữ liệu, hình ERD.

Chèn các bảng dưới đây **trước** hình ERD. Nếu giữ ERD ở cuối mục 3.7, đổi số hình ERD thành mục tiếp theo sau các bảng.

Đánh số bảng theo báo cáo hiện tại, bắt đầu từ **Bảng 3.14**. Nếu đã sửa trùng số Bảng 3.8 thì chỉnh lại cho khớp.

Hệ thống sử dụng Microsoft SQL Server. Khóa chính là mã tự tăng. Thời điểm hệ thống lưu theo giờ UTC. Ngày đặt và giờ chơi lưu theo giờ Việt Nam.

---

## 3.7.3. Bảng người dùng (Users)

Bảng Users lưu tài khoản Khách hàng và Quản trị viên. Email không được trùng. Mật khẩu chỉ lưu dạng đã mã hóa. Role nhận một trong hai giá trị Admin hoặc Customer. IsActive dùng để khóa hoặc mở tài khoản.

**Bảng 3.14. Bảng Users**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | UserId | INT | Khóa chính |
| 2 | FullName | NVARCHAR(100) | Họ tên |
| 3 | Email | NVARCHAR(150) | Email đăng nhập, không trùng |
| 4 | PasswordHash | NVARCHAR(255) | Mật khẩu đã mã hóa |
| 5 | Phone | VARCHAR(20) | Số điện thoại |
| 6 | Role | NVARCHAR(20) | Vai trò: Admin hoặc Customer |
| 7 | IsActive | BIT | 1: đang hoạt động; 0: bị khóa |
| 8 | CreatedAt | DATETIME2(0) | Thời điểm tạo |
| 9 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.4. Bảng phiên đăng nhập (RefreshTokens)

Bảng RefreshTokens lưu phiên đăng nhập dài hạn. Hệ thống không lưu vé gốc mà chỉ lưu bản băm. Khi đăng xuất hoặc làm mới phiên, bản ghi được đánh dấu thu hồi tại RevokedAt.

**Bảng 3.15. Bảng RefreshTokens**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | RefreshTokenId | BIGINT | Khóa chính |
| 2 | UserId | INT | Khóa ngoại đến Users |
| 3 | TokenHash | CHAR(64) | Bản băm của vé đăng nhập dài hạn |
| 4 | ExpiresAt | DATETIME2(0) | Thời điểm hết hạn |
| 5 | RevokedAt | DATETIME2(0) | Thời điểm thu hồi; để trống nếu còn hiệu lực |
| 6 | CreatedAt | DATETIME2(0) | Thời điểm tạo |

---

## 3.7.5. Bảng loại sân (FieldTypes)

Bảng FieldTypes lưu các loại sân như bóng đá, cầu lông, tennis, pickleball. Tên loại sân không trùng. Các sân cùng loại dùng chung khung giờ.

**Bảng 3.16. Bảng FieldTypes**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | FieldTypeId | INT | Khóa chính |
| 2 | Name | NVARCHAR(50) | Tên loại sân, không trùng |
| 3 | Description | NVARCHAR(255) | Mô tả |
| 4 | IsActive | BIT | Loại sân còn dùng hay đã tắt |
| 5 | CreatedAt | DATETIME2(0) | Thời điểm tạo |
| 6 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.6. Bảng sân (Fields)

Bảng Fields lưu từng sân cụ thể. Mỗi sân thuộc một loại sân. Status gồm Active (đang mở), Maintenance (bảo trì) và Inactive (ngừng hoạt động). Khách chỉ đặt được sân đang mở.

**Bảng 3.17. Bảng Fields**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | FieldId | INT | Khóa chính |
| 2 | FieldTypeId | INT | Khóa ngoại đến FieldTypes |
| 3 | Name | NVARCHAR(150) | Tên sân, không trùng |
| 4 | Address | NVARCHAR(255) | Địa chỉ |
| 5 | Description | NVARCHAR(2000) | Mô tả |
| 6 | ImageUrl | NVARCHAR(500) | Đường dẫn ảnh sân |
| 7 | Status | NVARCHAR(20) | Active, Maintenance hoặc Inactive |
| 8 | CreatedAt | DATETIME2(0) | Thời điểm tạo |
| 9 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.7. Bảng khung giờ (TimeSlots)

Bảng TimeSlots lưu khung giờ theo loại sân. Giờ kết thúc phải sau giờ bắt đầu. Hai khung giờ cùng loại không được chồng lên nhau.

**Bảng 3.18. Bảng TimeSlots**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | TimeSlotId | INT | Khóa chính |
| 2 | FieldTypeId | INT | Khóa ngoại đến FieldTypes |
| 3 | StartTime | TIME(0) | Giờ bắt đầu |
| 4 | EndTime | TIME(0) | Giờ kết thúc, phải sau giờ bắt đầu |
| 5 | IsActive | BIT | Khung giờ còn dùng hay đã tắt |
| 6 | CreatedAt | DATETIME2(0) | Thời điểm tạo |
| 7 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.8. Bảng giá (Prices)

Bảng Prices lưu giá theo ba yếu tố: sân, khung giờ và loại ngày. DayType gồm Weekday (ngày thường) và Weekend (thứ Bảy, Chủ nhật). Mỗi bộ sân + khung giờ + loại ngày chỉ có một mức giá. Nếu chưa có giá thì không cho đặt.

**Bảng 3.19. Bảng Prices**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | PriceId | INT | Khóa chính |
| 2 | FieldId | INT | Khóa ngoại đến Fields |
| 3 | TimeSlotId | INT | Khóa ngoại đến TimeSlots |
| 4 | DayType | NVARCHAR(10) | Weekday hoặc Weekend |
| 5 | Amount | DECIMAL(12,0) | Giá tiền (VND) |
| 6 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.9. Bảng ngày nghỉ sân (FieldClosures)

Bảng FieldClosures lưu ngày sân nghỉ hoặc bảo trì. Một sân không khai báo trùng một ngày nghỉ. Ngày đã khai báo thì khách không đặt được sân đó.

**Bảng 3.20. Bảng FieldClosures**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | FieldClosureId | INT | Khóa chính |
| 2 | FieldId | INT | Khóa ngoại đến Fields |
| 3 | ClosedDate | DATE | Ngày sân nghỉ |
| 4 | Reason | NVARCHAR(255) | Lý do nghỉ |
| 5 | CreatedAt | DATETIME2(0) | Thời điểm tạo |

---

## 3.7.10. Bảng đơn đặt sân (Bookings)

Bảng Bookings là bảng trung tâm của hệ thống. Mỗi đơn thuộc một người dùng, một sân và một khung giờ. Tổng tiền do hệ thống tính theo bảng giá. Status gồm Pending, Confirmed, Completed, Cancelled. PaymentMethod gồm Online và PayAtField. PaymentStatus gồm Unpaid, Paid, Refunded.

Ràng buộc chống đặt trùng: một sân, một khung giờ, một ngày chỉ có một đơn có trạng thái khác Cancelled.

**Bảng 3.21. Bảng Bookings**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | BookingId | INT | Khóa chính |
| 2 | BookingCode | VARCHAR(20) | Mã đơn, không trùng |
| 3 | UserId | INT | Khóa ngoại đến Users |
| 4 | FieldId | INT | Khóa ngoại đến Fields |
| 5 | TimeSlotId | INT | Khóa ngoại đến TimeSlots |
| 6 | BookingDate | DATE | Ngày chơi |
| 7 | StartTime | TIME(0) | Giờ bắt đầu tại thời điểm đặt |
| 8 | EndTime | TIME(0) | Giờ kết thúc tại thời điểm đặt |
| 9 | CustomerName | NVARCHAR(100) | Tên người nhận sân |
| 10 | CustomerPhone | VARCHAR(20) | Số điện thoại liên hệ |
| 11 | Note | NVARCHAR(500) | Ghi chú |
| 12 | TotalAmount | DECIMAL(12,0) | Tổng tiền do hệ thống tính |
| 13 | Status | NVARCHAR(20) | Pending, Confirmed, Completed, Cancelled |
| 14 | PaymentMethod | NVARCHAR(20) | Online hoặc PayAtField |
| 15 | PaymentStatus | NVARCHAR(20) | Unpaid, Paid, Refunded |
| 16 | PaidAt | DATETIME2(0) | Thời điểm ghi nhận thanh toán |
| 17 | HoldExpiresAt | DATETIME2(0) | Hạn giữ chỗ đơn trực tuyến |
| 18 | CancelledAt | DATETIME2(0) | Thời điểm hủy |
| 19 | CancelReason | NVARCHAR(255) | Lý do hủy |
| 20 | CreatedAt | DATETIME2(0) | Thời điểm tạo đơn |
| 21 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.11. Bảng tin tức (NewsPosts)

Bảng NewsPosts lưu bài tin trên website. Status gồm Draft (nháp) và Published (đã đăng). Trang khách chỉ hiển thị bài đã đăng.

**Bảng 3.22. Bảng NewsPosts**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | NewsPostId | INT | Khóa chính |
| 2 | Title | NVARCHAR(300) | Tiêu đề |
| 3 | Excerpt | NVARCHAR(1000) | Tóm tắt |
| 4 | ImageUrl | NVARCHAR(500) | Ảnh bài viết |
| 5 | Status | NVARCHAR(20) | Draft hoặc Published |
| 6 | CreatedAt | DATETIME2(0) | Thời điểm tạo |
| 7 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.12. Bảng đối tác (PartnerItems)

Bảng PartnerItems lưu thẻ đối tác hiển thị trên trang khách. IsActive dùng để ẩn hoặc hiện. SortOrder dùng để sắp xếp thứ tự.

**Bảng 3.23. Bảng PartnerItems**

| TT | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| 1 | PartnerItemId | INT | Khóa chính |
| 2 | Title | NVARCHAR(300) | Tên đối tác |
| 3 | ImageUrl | NVARCHAR(500) | Ảnh hoặc logo |
| 4 | IsFeatured | BIT | Có nổi bật hay không |
| 5 | SortOrder | INT | Thứ tự hiển thị |
| 6 | IsActive | BIT | Đang hiện trên trang khách hay đã ẩn |
| 7 | CreatedAt | DATETIME2(0) | Thời điểm tạo |
| 8 | UpdatedAt | DATETIME2(0) | Thời điểm cập nhật |

---

## 3.7.13. Sơ đồ quan hệ thực thể ERD

Giữ nguyên hình ERD và đoạn giải thích đã có trong báo cáo. Chỉ đổi số mục thành 3.7.13 nếu đã chèn các bảng 3.7.3 đến 3.7.12 ở trên.

Quan hệ chính: một người dùng có nhiều phiên đăng nhập và nhiều đơn đặt. Một loại sân có nhiều sân và nhiều khung giờ. Giá gắn với một sân và một khung giờ. Một sân có nhiều ngày nghỉ. Mỗi đơn thuộc một người dùng, một sân và một khung giờ. Tin tức và đối tác đứng riêng, không tham gia tính tiền hay giữ chỗ.
