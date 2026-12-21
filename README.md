# Website đặt sân thể thao trực tuyến

Hệ thống gồm trang web cho khách hàng và khu quản trị. Khách tìm sân, xem lịch, đặt chỗ, thanh toán mô phỏng hoặc chọn trả tại sân. Quản trị viên quản lý sân, giá, đơn đặt, tin tức, đối tác và thống kê.

Công nghệ: React 18, Vite, Node.js, Express 5, SQL Server.

## Yêu cầu

- Node.js 20 trở lên
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Git

## Cài đặt

### 1. Tải mã nguồn

```powershell
git clone https://github.com/mase2155/HTH_211211680_UTC.git
cd HTH_211211680_UTC
```

### 2. Tạo cơ sở dữ liệu

Mở SSMS, kết nối SQL Server bằng tài khoản có quyền tạo database, rồi chạy lần lượt hai file:

1. `database/SportBooking_CreateTables.sql`
2. `database/SportBooking_SeedData.sql`

File thứ nhất tạo database `SportBooking`, các bảng và tài khoản kết nối `sportbooking_app`. File thứ hai nạp loại sân, khung giờ, 12 sân, giá, tin tức, đối tác và tài khoản quản trị website.

Nếu SQL Server là bản Express, mở `backend/.env` sau bước 3 và đặt:

```text
DB_INSTANCE=SQLEXPRESS
```

### 3. Cấu hình và cài thư viện

Trong PowerShell:

```powershell
cd backend
copy .env.example .env
npm install

cd ..\frontend
copy .env.example .env
npm install
```

`backend/.env.example` đã khớp với hai file SQL. Có thể giữ nguyên khi chạy thử trên máy local. `JWT_ACCESS_SECRET` phải dài ít nhất 32 ký tự. Chuỗi trong file mẫu đã đủ độ dài.

### 4. Chạy chương trình

Mở hai cửa sổ terminal.

Cửa sổ 1, API:

```powershell
cd backend
npm run dev
```

API chạy tại `http://localhost:5000`, tiền tố `/api/v1`.

Cửa sổ 2, trang web:

```powershell
cd frontend
npm run dev
```

Mở `http://localhost:5173`.

## Tài khoản quản trị

Đăng nhập trên trang web, rồi vào `/admin`.

- Email: `hathehung260923@gmail.com`
- Mật khẩu: `Admin@123456`

Tài khoản này được tạo bởi `SportBooking_SeedData.sql`. Nếu email đã có trong database thì script không đổi mật khẩu cũ.

Khách hàng tự đăng ký trên trang Đăng ký.

## Dữ liệu sau khi cài

- 4 loại sân: bóng đá, cầu lông, tennis, pickleball
- 12 sân, mỗi loại 3 sân, kèm khung giờ và giá
- 5 tin tức và 5 đối tác
- Ảnh tin tức, đối tác nằm trong `frontend/public/news`

Đơn đặt chưa có sẵn. Đăng ký một tài khoản khách, rồi đặt sân để kiểm tra thanh toán, lịch sử và hủy đơn.

## Postman

Có thể import hai file trong thư mục `postman`:

- `SportBooking.postman_collection.json`
- `SportBooking.postman_environment.json`

## Lưu ý

Không chạy `npm run db:migrate` hoặc `npm run db:seed` trên máy vừa clone. Hai lệnh đó chỉ dùng cho máy phát triển có thư mục `database_original`, và thư mục này không có trên GitHub.

## Tác giả

Lê Đình Hùng — [mase2155](https://github.com/mase2155)
