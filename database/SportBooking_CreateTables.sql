-- =============================================================================
-- SportBooking_CreateTables.sql
-- Tạo database SportBooking, tài khoản kết nối API và toàn bộ bảng.
-- Chạy file này trước, rồi chạy SportBooking_SeedData.sql.
-- Có thể chạy lại: phần đã tồn tại sẽ được bỏ qua.
--
-- Tài khoản SQL khớp backend/.env.example:
--   DB_USER=sportbooking_app
--   DB_PASSWORD=HungMase@2005
-- Nếu login này đã có trên máy, script không đổi mật khẩu.
-- =============================================================================

USE master;
GO

IF DB_ID(N'SportBooking') IS NULL
BEGIN
    CREATE DATABASE SportBooking;
END
GO

USE SportBooking;
GO

-- Bảng theo dõi migration của backend
IF OBJECT_ID(N'dbo.SchemaMigrations', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SchemaMigrations (
        Name      NVARCHAR(200) NOT NULL CONSTRAINT PK_SchemaMigrations PRIMARY KEY,
        Checksum  CHAR(64) NOT NULL,
        AppliedAt DATETIME2(0) NOT NULL CONSTRAINT DF_SchemaMigrations_AppliedAt DEFAULT SYSUTCDATETIME()
    );
END
GO

IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users (
        UserId        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
        FullName      NVARCHAR(100) NOT NULL,
        Email         NVARCHAR(150) NOT NULL CONSTRAINT UQ_Users_Email UNIQUE,
        PasswordHash  NVARCHAR(255) NOT NULL,
        Phone         VARCHAR(20) NULL,
        Role          NVARCHAR(20) NOT NULL CONSTRAINT DF_Users_Role DEFAULT N'Customer',
        IsActive      BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT 1,
        CreatedAt     DATETIME2(0) NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt     DATETIME2(0) NOT NULL CONSTRAINT DF_Users_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_Users_Role CHECK (Role IN (N'Admin', N'Customer'))
    );
END
GO

IF OBJECT_ID(N'dbo.RefreshTokens', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.RefreshTokens (
        RefreshTokenId BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_RefreshTokens PRIMARY KEY,
        UserId         INT NOT NULL CONSTRAINT FK_RefreshTokens_Users REFERENCES dbo.Users (UserId) ON DELETE CASCADE,
        TokenHash      CHAR(64) NOT NULL CONSTRAINT UQ_RefreshTokens_TokenHash UNIQUE,
        ExpiresAt      DATETIME2(0) NOT NULL,
        RevokedAt      DATETIME2(0) NULL,
        CreatedAt      DATETIME2(0) NOT NULL CONSTRAINT DF_RefreshTokens_CreatedAt DEFAULT SYSUTCDATETIME()
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RefreshTokens_UserId' AND object_id = OBJECT_ID(N'dbo.RefreshTokens'))
    CREATE INDEX IX_RefreshTokens_UserId ON dbo.RefreshTokens (UserId);
GO

IF OBJECT_ID(N'dbo.FieldTypes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FieldTypes (
        FieldTypeId  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FieldTypes PRIMARY KEY,
        Name         NVARCHAR(50) NOT NULL CONSTRAINT UQ_FieldTypes_Name UNIQUE,
        Description  NVARCHAR(255) NULL,
        IsActive     BIT NOT NULL CONSTRAINT DF_FieldTypes_IsActive DEFAULT 1,
        CreatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_FieldTypes_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_FieldTypes_UpdatedAt DEFAULT SYSUTCDATETIME()
    );
END
GO

IF OBJECT_ID(N'dbo.Fields', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Fields (
        FieldId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Fields PRIMARY KEY,
        FieldTypeId  INT NOT NULL CONSTRAINT FK_Fields_FieldTypes REFERENCES dbo.FieldTypes (FieldTypeId),
        Name         NVARCHAR(150) NOT NULL CONSTRAINT UQ_Fields_Name UNIQUE,
        Address      NVARCHAR(255) NOT NULL,
        Description  NVARCHAR(2000) NULL,
        ImageUrl     NVARCHAR(500) NULL,
        Status       NVARCHAR(20) NOT NULL CONSTRAINT DF_Fields_Status DEFAULT N'Active',
        CreatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_Fields_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_Fields_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_Fields_Status CHECK (Status IN (N'Active', N'Maintenance', N'Inactive'))
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Fields_FieldTypeId' AND object_id = OBJECT_ID(N'dbo.Fields'))
    CREATE INDEX IX_Fields_FieldTypeId ON dbo.Fields (FieldTypeId);
GO

IF OBJECT_ID(N'dbo.TimeSlots', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TimeSlots (
        TimeSlotId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_TimeSlots PRIMARY KEY,
        FieldTypeId  INT NOT NULL CONSTRAINT FK_TimeSlots_FieldTypes REFERENCES dbo.FieldTypes (FieldTypeId),
        StartTime    TIME(0) NOT NULL,
        EndTime      TIME(0) NOT NULL,
        IsActive     BIT NOT NULL CONSTRAINT DF_TimeSlots_IsActive DEFAULT 1,
        CreatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_TimeSlots_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_TimeSlots_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_TimeSlots_Range CHECK (EndTime > StartTime),
        CONSTRAINT UQ_TimeSlots_Type_Range UNIQUE (FieldTypeId, StartTime, EndTime)
    );
END
GO

IF OBJECT_ID(N'dbo.Prices', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Prices (
        PriceId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Prices PRIMARY KEY,
        FieldId     INT NOT NULL CONSTRAINT FK_Prices_Fields REFERENCES dbo.Fields (FieldId) ON DELETE CASCADE,
        TimeSlotId  INT NOT NULL CONSTRAINT FK_Prices_TimeSlots REFERENCES dbo.TimeSlots (TimeSlotId) ON DELETE CASCADE,
        DayType     NVARCHAR(10) NOT NULL,
        Amount      DECIMAL(12, 0) NOT NULL,
        UpdatedAt   DATETIME2(0) NOT NULL CONSTRAINT DF_Prices_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_Prices_DayType CHECK (DayType IN (N'Weekday', N'Weekend')),
        CONSTRAINT CK_Prices_Amount CHECK (Amount >= 0),
        CONSTRAINT UQ_Prices_Field_Slot_Day UNIQUE (FieldId, TimeSlotId, DayType)
    );
END
GO

IF OBJECT_ID(N'dbo.FieldClosures', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FieldClosures (
        FieldClosureId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FieldClosures PRIMARY KEY,
        FieldId        INT NOT NULL CONSTRAINT FK_FieldClosures_Fields REFERENCES dbo.Fields (FieldId) ON DELETE CASCADE,
        ClosedDate     DATE NOT NULL,
        Reason         NVARCHAR(255) NULL,
        CreatedAt      DATETIME2(0) NOT NULL CONSTRAINT DF_FieldClosures_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_FieldClosures_Field_Date UNIQUE (FieldId, ClosedDate)
    );
END
GO

IF OBJECT_ID(N'dbo.Bookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Bookings (
        BookingId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Bookings PRIMARY KEY,
        BookingCode    VARCHAR(20) NOT NULL CONSTRAINT UQ_Bookings_Code UNIQUE,
        UserId         INT NOT NULL CONSTRAINT FK_Bookings_Users REFERENCES dbo.Users (UserId),
        FieldId        INT NOT NULL CONSTRAINT FK_Bookings_Fields REFERENCES dbo.Fields (FieldId),
        TimeSlotId     INT NOT NULL CONSTRAINT FK_Bookings_TimeSlots REFERENCES dbo.TimeSlots (TimeSlotId),
        BookingDate    DATE NOT NULL,
        StartTime      TIME(0) NOT NULL,
        EndTime        TIME(0) NOT NULL,
        CustomerName   NVARCHAR(100) NOT NULL,
        CustomerPhone  VARCHAR(20) NOT NULL,
        Note           NVARCHAR(500) NULL,
        TotalAmount    DECIMAL(12, 0) NOT NULL,
        Status         NVARCHAR(20) NOT NULL CONSTRAINT DF_Bookings_Status DEFAULT N'Pending',
        PaymentMethod  NVARCHAR(20) NOT NULL,
        PaymentStatus  NVARCHAR(20) NOT NULL CONSTRAINT DF_Bookings_PaymentStatus DEFAULT N'Unpaid',
        PaidAt         DATETIME2(0) NULL,
        HoldExpiresAt  DATETIME2(0) NULL,
        CancelledAt    DATETIME2(0) NULL,
        CancelReason   NVARCHAR(255) NULL,
        CreatedAt      DATETIME2(0) NOT NULL CONSTRAINT DF_Bookings_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt      DATETIME2(0) NOT NULL CONSTRAINT DF_Bookings_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_Bookings_Status CHECK (Status IN (N'Pending', N'Confirmed', N'Completed', N'Cancelled')),
        CONSTRAINT CK_Bookings_PaymentMethod CHECK (PaymentMethod IN (N'Online', N'PayAtField')),
        CONSTRAINT CK_Bookings_PaymentStatus CHECK (PaymentStatus IN (N'Unpaid', N'Paid', N'Refunded')),
        CONSTRAINT CK_Bookings_TotalAmount CHECK (TotalAmount >= 0)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Bookings_ActiveSlot' AND object_id = OBJECT_ID(N'dbo.Bookings'))
    CREATE UNIQUE INDEX UX_Bookings_ActiveSlot
        ON dbo.Bookings (FieldId, TimeSlotId, BookingDate)
        WHERE Status <> N'Cancelled';
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Bookings_UserId_CreatedAt' AND object_id = OBJECT_ID(N'dbo.Bookings'))
    CREATE INDEX IX_Bookings_UserId_CreatedAt ON dbo.Bookings (UserId, CreatedAt DESC);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Bookings_BookingDate' AND object_id = OBJECT_ID(N'dbo.Bookings'))
    CREATE INDEX IX_Bookings_BookingDate ON dbo.Bookings (BookingDate)
        INCLUDE (FieldId, Status, PaymentStatus, TotalAmount);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Bookings_HoldExpiresAt' AND object_id = OBJECT_ID(N'dbo.Bookings'))
    CREATE INDEX IX_Bookings_HoldExpiresAt ON dbo.Bookings (HoldExpiresAt)
        WHERE HoldExpiresAt IS NOT NULL;
GO

IF OBJECT_ID(N'dbo.NewsPosts', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.NewsPosts (
        NewsPostId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_NewsPosts PRIMARY KEY,
        Title        NVARCHAR(300) NOT NULL,
        Excerpt      NVARCHAR(1000) NULL,
        ImageUrl     NVARCHAR(500) NULL,
        Status       NVARCHAR(20) NOT NULL CONSTRAINT DF_NewsPosts_Status DEFAULT N'Draft',
        CreatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_NewsPosts_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_NewsPosts_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_NewsPosts_Status CHECK (Status IN (N'Draft', N'Published'))
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_NewsPosts_Status_UpdatedAt' AND object_id = OBJECT_ID(N'dbo.NewsPosts'))
    CREATE INDEX IX_NewsPosts_Status_UpdatedAt ON dbo.NewsPosts (Status, UpdatedAt DESC);
GO

IF OBJECT_ID(N'dbo.PartnerItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PartnerItems (
        PartnerItemId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PartnerItems PRIMARY KEY,
        Title         NVARCHAR(300) NOT NULL,
        ImageUrl      NVARCHAR(500) NULL,
        IsFeatured    BIT NOT NULL CONSTRAINT DF_PartnerItems_IsFeatured DEFAULT 0,
        SortOrder     INT NOT NULL CONSTRAINT DF_PartnerItems_SortOrder DEFAULT 0,
        IsActive      BIT NOT NULL CONSTRAINT DF_PartnerItems_IsActive DEFAULT 1,
        CreatedAt     DATETIME2(0) NOT NULL CONSTRAINT DF_PartnerItems_CreatedAt DEFAULT SYSUTCDATETIME(),
        UpdatedAt     DATETIME2(0) NOT NULL CONSTRAINT DF_PartnerItems_UpdatedAt DEFAULT SYSUTCDATETIME()
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PartnerItems_Active_Sort' AND object_id = OBJECT_ID(N'dbo.PartnerItems'))
    CREATE INDEX IX_PartnerItems_Active_Sort ON dbo.PartnerItems (IsActive, SortOrder, PartnerItemId);
GO

USE master;
GO

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'sportbooking_app')
BEGIN
    CREATE LOGIN sportbooking_app
        WITH PASSWORD = N'HungMase@2005',
             CHECK_POLICY = ON,
             CHECK_EXPIRATION = OFF;
END
GO

USE SportBooking;
GO

IF SUSER_SID(N'sportbooking_app') IS NOT NULL
   AND NOT EXISTS (
        SELECT 1
        FROM sys.database_principals
        WHERE sid = SUSER_SID(N'sportbooking_app')
   )
BEGIN
    CREATE USER sportbooking_app FOR LOGIN sportbooking_app;
END
GO

DECLARE @dbUser SYSNAME = (
    SELECT name
    FROM sys.database_principals
    WHERE sid = SUSER_SID(N'sportbooking_app')
);

IF @dbUser IS NOT NULL
   AND NOT EXISTS (
        SELECT 1
        FROM sys.database_role_members rm
        INNER JOIN sys.database_principals rolePrincipal ON rm.role_principal_id = rolePrincipal.principal_id
        INNER JOIN sys.database_principals memberPrincipal ON rm.member_principal_id = memberPrincipal.principal_id
        WHERE rolePrincipal.name = N'db_owner'
          AND memberPrincipal.name = @dbUser
   )
BEGIN
    DECLARE @sql NVARCHAR(400) = N'ALTER ROLE db_owner ADD MEMBER ' + QUOTENAME(@dbUser);
    EXEC (@sql);
END
GO

PRINT N'Hoàn tất: database SportBooking đã có đủ các bảng và tài khoản kết nối.';
GO
