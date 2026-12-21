-- =============================================================================
-- SportBooking_SeedData.sql
-- Nạp dữ liệu mẫu cho database SportBooking.
-- Chạy sau SportBooking_CreateTables.sql.
-- Có thể chạy lại: dữ liệu đã có sẽ không bị nhân đôi.
--
-- Tài khoản quản trị trên website, chỉ được tạo khi email chưa tồn tại:
--   Email:    hathehung260923@gmail.com
--   Mật khẩu: Admin@123456
-- =============================================================================

USE SportBooking;
GO

IF OBJECT_ID(N'dbo.FieldTypes', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Fields', N'U') IS NULL
   OR OBJECT_ID(N'dbo.TimeSlots', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Prices', N'U') IS NULL
   OR OBJECT_ID(N'dbo.NewsPosts', N'U') IS NULL
   OR OBJECT_ID(N'dbo.PartnerItems', N'U') IS NULL
BEGIN
    RAISERROR(N'Chưa có đủ bảng. Hãy chạy SportBooking_CreateTables.sql trước.', 16, 1);
    RETURN;
END
GO

-- -----------------------------------------------------------------------------
-- 1. Loại sân, khung giờ, sân, giá
-- -----------------------------------------------------------------------------
INSERT INTO dbo.FieldTypes (Name, Description)
SELECT v.Name, v.Description
FROM (VALUES
    (N'Bóng đá',    N'Sân bóng đá cỏ nhân tạo 5 - 7 người'),
    (N'Cầu lông',   N'Sân cầu lông trong nhà tiêu chuẩn thi đấu'),
    (N'Tennis',     N'Sân tennis mặt cứng'),
    (N'Pickleball', N'Sân pickleball trong nhà')
) AS v(Name, Description)
WHERE NOT EXISTS (SELECT 1 FROM dbo.FieldTypes ft WHERE ft.Name = v.Name);

INSERT INTO dbo.TimeSlots (FieldTypeId, StartTime, EndTime)
SELECT ft.FieldTypeId, CAST(v.StartTime AS TIME(0)), CAST(v.EndTime AS TIME(0))
FROM (VALUES
    (N'Bóng đá', '06:00', '07:30'), (N'Bóng đá', '07:30', '09:00'),
    (N'Bóng đá', '16:00', '17:30'), (N'Bóng đá', '17:30', '19:00'),
    (N'Bóng đá', '19:00', '20:30'), (N'Bóng đá', '20:30', '22:00'),
    (N'Cầu lông', '06:00', '07:00'), (N'Cầu lông', '07:00', '08:00'),
    (N'Cầu lông', '08:00', '09:00'), (N'Cầu lông', '17:00', '18:00'),
    (N'Cầu lông', '18:00', '19:00'), (N'Cầu lông', '19:00', '20:00'),
    (N'Cầu lông', '20:00', '21:00'), (N'Cầu lông', '21:00', '22:00'),
    (N'Tennis', '06:00', '07:00'), (N'Tennis', '07:00', '08:00'),
    (N'Tennis', '16:00', '17:00'), (N'Tennis', '17:00', '18:00'),
    (N'Tennis', '18:00', '19:00'), (N'Tennis', '19:00', '20:00'),
    (N'Pickleball', '06:00', '07:00'), (N'Pickleball', '07:00', '08:00'),
    (N'Pickleball', '17:00', '18:00'), (N'Pickleball', '18:00', '19:00'),
    (N'Pickleball', '19:00', '20:00'), (N'Pickleball', '20:00', '21:00')
) AS v(TypeName, StartTime, EndTime)
JOIN dbo.FieldTypes ft ON ft.Name = v.TypeName
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.TimeSlots t
    WHERE t.FieldTypeId = ft.FieldTypeId
      AND t.StartTime = CAST(v.StartTime AS TIME(0))
      AND t.EndTime = CAST(v.EndTime AS TIME(0))
);

INSERT INTO dbo.Fields (FieldTypeId, Name, Address, Description)
SELECT ft.FieldTypeId, v.Name, v.Address, v.Description
FROM (VALUES
    (N'Bóng đá', N'Bóng đá - Sân số 1', N'45 Cầu Giấy, Nghĩa Đô, Hà Nội', N'Sân 5 người, cỏ nhân tạo thế hệ mới, có đèn chiếu sáng.'),
    (N'Bóng đá', N'Bóng đá - Sân số 2', N'45 Cầu Giấy, Nghĩa Đô, Hà Nội', N'Sân 5 người, có mái che khán đài.'),
    (N'Bóng đá', N'Bóng đá - Sân số 3', N'45 Cầu Giấy, Nghĩa Đô, Hà Nội', N'Sân 7 người, phù hợp giao hữu.'),
    (N'Cầu lông', N'Cầu lông - Sân số 1', N'132 Cầu Giấy, Nghĩa Đô, Hà Nội', N'Thảm tiêu chuẩn BWF, ánh sáng chống chói.'),
    (N'Cầu lông', N'Cầu lông - Sân số 2', N'132 Cầu Giấy, Nghĩa Đô, Hà Nội', N'Thảm tiêu chuẩn BWF.'),
    (N'Cầu lông', N'Cầu lông - Sân số 3', N'132 Cầu Giấy, Nghĩa Đô, Hà Nội', N'Sân trong nhà, có điều hòa.'),
    (N'Tennis', N'Tennis - Sân số 1', N'Khu đô thị An Khánh, Hoài Đức, Hà Nội', N'Mặt sân asphalt nhiều lớp sơn, giảm chấn.'),
    (N'Tennis', N'Tennis - Sân số 2', N'Khu đô thị An Khánh, Hoài Đức, Hà Nội', N'Mặt sân cứng, có đèn đêm.'),
    (N'Tennis', N'Tennis - Sân số 3', N'Khu đô thị An Khánh, Hoài Đức, Hà Nội', N'Sân có mái che một phần.'),
    (N'Pickleball', N'Pickleball - Sân số 1', N'521 Minh Khai, Hai Bà Trưng, Hà Nội', N'Sân trong nhà, mặt sân chống trơn.'),
    (N'Pickleball', N'Pickleball - Sân số 2', N'521 Minh Khai, Hai Bà Trưng, Hà Nội', N'Sân trong nhà, có cho thuê vợt.'),
    (N'Pickleball', N'Pickleball - Sân số 3', N'521 Minh Khai, Hai Bà Trưng, Hà Nội', N'Sân trong nhà, ánh sáng LED.')
) AS v(TypeName, Name, Address, Description)
JOIN dbo.FieldTypes ft ON ft.Name = v.TypeName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Fields f WHERE f.Name = v.Name);

-- Giá: giờ vàng 17:00-21:00 nhân 1.5; cuối tuần cộng phụ phí
INSERT INTO dbo.Prices (FieldId, TimeSlotId, DayType, Amount)
SELECT f.FieldId, ts.TimeSlotId, d.DayType,
       CAST(bp.BasePrice
            * (CASE WHEN ts.StartTime >= '17:00' AND ts.StartTime < '21:00' THEN 1.5 ELSE 1 END)
            + (CASE WHEN d.DayType = N'Weekend' THEN bp.WeekendExtra ELSE 0 END) AS DECIMAL(12, 0))
FROM dbo.Fields f
JOIN dbo.FieldTypes ft ON ft.FieldTypeId = f.FieldTypeId
JOIN (VALUES
    (N'Bóng đá', 300000, 50000),
    (N'Cầu lông', 80000, 20000),
    (N'Tennis', 150000, 50000),
    (N'Pickleball', 120000, 30000)
) AS bp(TypeName, BasePrice, WeekendExtra) ON bp.TypeName = ft.Name
JOIN dbo.TimeSlots ts ON ts.FieldTypeId = f.FieldTypeId
CROSS JOIN (VALUES (N'Weekday'), (N'Weekend')) AS d(DayType)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Prices p
    WHERE p.FieldId = f.FieldId AND p.TimeSlotId = ts.TimeSlotId AND p.DayType = d.DayType
);
GO

-- -----------------------------------------------------------------------------
-- 2. Tin tức và đối tác mẫu
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.NewsPosts WHERE Title = N'Trạm Cầu Lông Station Badminton – Cụm 9 sân cầu lông hot nhất Cầu Giấy')
INSERT INTO dbo.NewsPosts (Title, Excerpt, ImageUrl, Status)
VALUES (
  N'Trạm Cầu Lông Station Badminton – Cụm 9 sân cầu lông hot nhất Cầu Giấy',
  N'Nếu bạn đang tìm một địa điểm chơi cầu lông sang xịn mịn tại khu vực Cầu Giấy, Trạm Cầu Lông Station Badminton là một cái tên đáng để trải nghiệm.',
  N'/news/badminton.png',
  N'Published'
);

IF NOT EXISTS (SELECT 1 FROM dbo.NewsPosts WHERE Title = N'Sân bóng Nguyên Dương - 45 Đường Cầu Giấy')
INSERT INTO dbo.NewsPosts (Title, Excerpt, ImageUrl, Status)
VALUES (
  N'Sân bóng Nguyên Dương - 45 Đường Cầu Giấy',
  N'Một sân đá bóng trực thuộc phường Nghĩa Đô trú tại số 45 Cầu Giấy cực kì sang xịn mịn với cảnh quan đẹp cùng chất lượng mặt cỏ tốt.',
  N'/news/football.webp',
  N'Published'
);

IF NOT EXISTS (SELECT 1 FROM dbo.NewsPosts WHERE Title = N'Cụm sân tập luyện Ông Mập Pickleball - Sân 521 Minh Khai')
INSERT INTO dbo.NewsPosts (Title, Excerpt, ImageUrl, Status)
VALUES (
  N'Cụm sân tập luyện Ông Mập Pickleball - Sân 521 Minh Khai',
  N'Địa điểm chơi Pickleball trong nhà tại khu vực Minh Khai, Hà Nội — lựa chọn đáng tham khảo.',
  N'/news/pickleball.png',
  N'Published'
);

IF NOT EXISTS (SELECT 1 FROM dbo.NewsPosts WHERE Title = N'Cụm 5 sân hot nhất khu đô thị An Khánh - Win Win Tennis')
INSERT INTO dbo.NewsPosts (Title, Excerpt, ImageUrl, Status)
VALUES (
  N'Cụm 5 sân hot nhất khu đô thị An Khánh - Win Win Tennis',
  N'Mặt sân asphalt nhiều lớp sơn, giảm chấn; màu xanh dương mát mẻ, dễ theo dõi bóng.',
  N'/news/tennis.jpg',
  N'Published'
);

IF NOT EXISTS (SELECT 1 FROM dbo.NewsPosts WHERE Title = N'Sân thể thao đa năng ALOBO Hub - Thanh Xuân')
INSERT INTO dbo.NewsPosts (Title, Excerpt, ImageUrl, Status)
VALUES (
  N'Sân thể thao đa năng ALOBO Hub - Thanh Xuân',
  N'Cụm sân đa môn tại Thanh Xuân — minh họa thêm bài tin mà không cần xóa bài cũ; trang Tin tức tự hiển thị thêm khối nội dung.',
  N'/news/football.webp',
  N'Published'
);

IF NOT EXISTS (SELECT 1 FROM dbo.PartnerItems WHERE Title = N'Trạm Cầu Lông Station Badminton - Cụm 9 sân cầu lông hot nhất Cầu Giấy')
INSERT INTO dbo.PartnerItems (Title, ImageUrl, IsFeatured, SortOrder, IsActive)
VALUES (N'Trạm Cầu Lông Station Badminton - Cụm 9 sân cầu lông hot nhất Cầu Giấy', N'/news/badminton.png', 1, 1, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.PartnerItems WHERE Title = N'Sân bóng Nguyên Dương - 45 Đường Cầu Giấy')
INSERT INTO dbo.PartnerItems (Title, ImageUrl, IsFeatured, SortOrder, IsActive)
VALUES (N'Sân bóng Nguyên Dương - 45 Đường Cầu Giấy', N'/news/football.webp', 1, 2, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.PartnerItems WHERE Title = N'Cụm sân tập luyện Ông Mập Pickleball - Sân 521 Minh Khai')
INSERT INTO dbo.PartnerItems (Title, ImageUrl, IsFeatured, SortOrder, IsActive)
VALUES (N'Cụm sân tập luyện Ông Mập Pickleball - Sân 521 Minh Khai', N'/news/pickleball.png', 1, 3, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.PartnerItems WHERE Title = N'Cụm 5 sân hot nhất khu đô thị An Khánh - Win Win Tennis')
INSERT INTO dbo.PartnerItems (Title, ImageUrl, IsFeatured, SortOrder, IsActive)
VALUES (N'Cụm 5 sân hot nhất khu đô thị An Khánh - Win Win Tennis', N'/news/tennis.jpg', 0, 4, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.PartnerItems WHERE Title = N'ALOBO Hub - Đa môn thể thao Thanh Xuân')
INSERT INTO dbo.PartnerItems (Title, ImageUrl, IsFeatured, SortOrder, IsActive)
VALUES (N'ALOBO Hub - Đa môn thể thao Thanh Xuân', N'/news/pickleball.png', 0, 5, 1);
GO

-- -----------------------------------------------------------------------------
-- 3. Tài khoản quản trị để đăng nhập khu /admin
-- Mật khẩu Admin@123456 đã được băm bằng bcrypt, 12 vòng.
-- Không ghi đè mật khẩu nếu email này đã có.
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'hathehung260923@gmail.com')
BEGIN
    INSERT INTO dbo.Users (FullName, Email, PasswordHash, Phone, Role, IsActive)
    VALUES (
        N'Hà Thế Hưng',
        N'hathehung260923@gmail.com',
        N'$2b$12$zP1.HL.t5ag0DhDolfHyeevqLycUBGGHKDbMLr/CL3cMVT2D4Qchi',
        N'0818269203',
        N'Admin',
        1
    );
END
GO

PRINT N'Hoàn tất: đã nạp dữ liệu mẫu cho SportBooking.';
GO
