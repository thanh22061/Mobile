CREATE DATABASE fruitshop_api;
GO
USE fruitshop_api;
GO

-- 1. BẢNG DANH MỤC (Trái cây nhiệt đới, Nhập khẩu, Sấy khô...)
CREATE TABLE Categories (
    Id INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(MAX)
);

-- 2. BẢNG TÀI KHOẢN (Tích hợp Social Login)
CREATE TABLE Users (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Username VARCHAR(50) UNIQUE NULL,       -- Có thể null nếu đăng nhập Social
    PasswordHash NVARCHAR(MAX) NULL,        -- Có thể null nếu đăng nhập Social
    Role NVARCHAR(20) DEFAULT 'Customer',   -- Admin, Staff, Customer

    -- Các trường cho Google/Facebook
    Provider NVARCHAR(50) DEFAULT 'Local',  -- Local, Google, Facebook
    ExternalId NVARCHAR(MAX) NULL,          -- ID định danh từ Google/FB

    Status BIT DEFAULT 1,                  -- 1: Hoạt động, 0: Khóa
    CreatedAt DATETIME DEFAULT GETDATE()
);

ALTER TABLE Users ADD GoogleId NVARCHAR(MAX) NULL;
ALTER TABLE Users ADD FacebookId NVARCHAR(MAX) NULL;

-- 3. BẢNG THÔNG TIN CÁ NHÂN (Liên kết 1-1 với Users)
CREATE TABLE UserProfiles (
    Id INT PRIMARY KEY IDENTITY(1,1),
    UserId INT UNIQUE FOREIGN KEY REFERENCES Users(Id),
    FullName NVARCHAR(100),
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(15),
    Address NVARCHAR(255),
    Avatar NVARCHAR(MAX),   -- Link ảnh từ Google/FB hoặc admin upload
    BirthDate DATE
);

-- 4. BẢNG SẢN PHẨM (Hoa quả tươi, hoa quả sấy, combo...)
CREATE TABLE Products (
    Id INT PRIMARY KEY IDENTITY(1,1),
    CategoryId INT FOREIGN KEY REFERENCES Categories(Id),
    ProductName NVARCHAR(200) NOT NULL,
    Price DECIMAL(18,2) NOT NULL,           -- Giá theo đơn vị (kg, hộp, túi...)
    StockQuantity INT DEFAULT 0,            -- Tồn kho (kg hoặc số lượng)
    MainImage NVARCHAR(MAX),
    Unit NVARCHAR(50) DEFAULT N'kg',        -- Đơn vị bán: kg, hộp, túi, thùng

    -- --- THUỘC TÍNH RIÊNG CHO HOA QUẢ TƯƠI ---
    Origin NVARCHAR(200),                   -- Xuất xứ (Vd: Đà Lạt, Nhập Mỹ, Nhập Úc)
    HarvestDate DATE,                       -- Ngày thu hoạch / nhập hàng
    ExpiryDate DATE,                        -- Ngày hết hạn / hết tươi
    WeightPerUnit DECIMAL(10,3),            -- Khối lượng trung bình mỗi đơn vị (kg)
    QualityGrade NVARCHAR(50),              -- Hạng chất lượng (VD: Loại 1, Premium, VietGAP)
    StorageCondition NVARCHAR(200),         -- Điều kiện bảo quản (Vd: Để nơi thoáng mát, 2-8°C)
    Sweetness NVARCHAR(50),                 -- Độ ngọt (Vd: Ngọt vừa, Rất ngọt, Chua ngọt)
    IsOrganic BIT DEFAULT 0,               -- 1: Hữu cơ, 0: Thông thường
    IsImported BIT DEFAULT 0,              -- 1: Nhập khẩu, 0: Trong nước

    -- --- PHẦN MÔ TẢ DÀI ---
    FullDescription NVARCHAR(MAX),          -- Bài viết chi tiết (dạng HTML hoặc Text dài)

    CreatedAt DATETIME DEFAULT GETDATE()
);

ALTER TABLE Products
ADD
    DiscountPrice DECIMAL(18,2) NULL,       -- Giá sau khi giảm (nếu có)
    DiscountPercent INT NULL,               -- Phần trăm giảm (ví dụ: 10, 20)
    IsDiscount BIT DEFAULT 0;              -- 1: Đang giảm giá, 0: Không

-- 5. BẢNG ALBUM ẢNH SẢN PHẨM (Nhiều ảnh mẫu)
CREATE TABLE ProductImages (
    Id INT PRIMARY KEY IDENTITY(1,1),
    ProductId INT FOREIGN KEY REFERENCES Products(Id),
    ImageUrl NVARCHAR(MAX) NOT NULL,
    IsDefault BIT DEFAULT 0
);

-- 6. BẢNG GIỎ HÀNG (Mỗi user 1 giỏ)
CREATE TABLE Carts (
    Id INT PRIMARY KEY IDENTITY(1,1),
    UserId INT UNIQUE FOREIGN KEY REFERENCES Users(Id),
    UpdatedAt DATETIME DEFAULT GETDATE()
);

-- 7. CHI TIẾT GIỎ HÀNG
CREATE TABLE CartItems (
    Id INT PRIMARY KEY IDENTITY(1,1),
    CartId INT FOREIGN KEY REFERENCES Carts(Id),
    ProductId INT FOREIGN KEY REFERENCES Products(Id),
    Quantity DECIMAL(10,3) NOT NULL,        -- Số lượng (kg hoặc số hộp/túi)
    AddedDate DATETIME DEFAULT GETDATE()
);

-- 8. HỆ THỐNG CHAT (Hỗ trợ khách và thành viên)
CREATE TABLE Conversations (
    Id INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NULL FOREIGN KEY REFERENCES Users(Id),   -- NULL nếu là khách (Guest)
    GuestSessionId VARCHAR(100) NULL,                   -- ID định danh cho khách chưa login
    CreatedAt DATETIME DEFAULT GETDATE(),
    IsClosed BIT DEFAULT 0
);

CREATE TABLE Messages (
    Id INT PRIMARY KEY IDENTITY(1,1),
    ConversationId INT FOREIGN KEY REFERENCES Conversations(Id),
    SenderType NVARCHAR(20),    -- 'Admin', 'Staff', 'Customer', 'Guest'
    SenderId INT NULL,           -- Link tới Users(Id) nếu không phải Guest
    MessageText NVARCHAR(MAX) NOT NULL,
    IsRead BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- 9. BẢNG ĐƠN HÀNG (Hóa đơn tổng)
CREATE TABLE Orders (
    Id INT PRIMARY KEY IDENTITY(1,1),
    UserId INT FOREIGN KEY REFERENCES Users(Id),
    OrderDate DATETIME DEFAULT GETDATE(),
    FullName NVARCHAR(200) NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    Address NVARCHAR(500) NOT NULL,
    Note NVARCHAR(1000),
    TotalAmount DECIMAL(18,2),
    Status NVARCHAR(50) DEFAULT N'Chờ xác nhận'
    -- Trạng thái: Chờ xác nhận, Đang chuẩn bị, Đang giao, Đã giao, Hủy
);

ALTER TABLE Orders
ADD DeliveredDate DATETIME NULL;

-- 10. BẢNG CHI TIẾT ĐƠN HÀNG
-- (Lưu lại giá lúc mua để tránh sau này sản phẩm thay đổi giá làm sai lệch hóa đơn)
CREATE TABLE OrderDetails (
    Id INT PRIMARY KEY IDENTITY(1,1),
    OrderId INT FOREIGN KEY REFERENCES Orders(Id),
    ProductId INT FOREIGN KEY REFERENCES Products(Id),
    Price DECIMAL(18,2) NOT NULL,           -- Giá tại thời điểm mua
    Quantity DECIMAL(10,3) NOT NULL,        -- Số lượng (kg hoặc hộp/túi)
    Unit NVARCHAR(50)                       -- Đơn vị tại thời điểm mua
);

-- 11. BẢNG THANH TOÁN
CREATE TABLE Payments (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    PaymentMethod NVARCHAR(50),             -- COD, VNPay, Momo, BankTransfer
    Amount DECIMAL(18,2),
    Status NVARCHAR(50),
    TransactionId NVARCHAR(100),
    CreatedAt DATETIME DEFAULT GETDATE(),
    PaidAt DATETIME NULL,
    Method NVARCHAR(50),
    TxnRef NVARCHAR(100),
    UpdatedAt DATETIME NULL,
    VnpTransactionNo NVARCHAR(100)
);

-- =============================================
-- DỮ LIỆU MẪU (SEED DATA)
-- =============================================

-- Thêm danh mục hoa quả
INSERT INTO Categories (CategoryName, Description) VALUES
    (N'Trái cây nhiệt đới', N'Xoài, dứa, mít, sầu riêng, chôm chôm...'),
    (N'Trái cây nhập khẩu', N'Táo Mỹ, lê Hàn, nho Úc, cam Sunkist...'),
    (N'Trái cây sấy khô', N'Xoài sấy, chuối sấy, vải sấy...'),
    (N'Combo & Giỏ quà', N'Giỏ hoa quả quà tặng, combo dinh dưỡng...');

-- Tạo tài khoản Admin
INSERT INTO Users (Username, PasswordHash, Role, Provider, Status)
VALUES ('adminmana', '12345678', 'Admin', 'Local', 1);

INSERT INTO UserProfiles (UserId, FullName, Email, Phone, Address)
VALUES (SCOPE_IDENTITY(), N'Quản trị viên ManaFruit', 'admin@manafruit.com', '0999888777', N'Hệ thống ManaFruit');

-- Tạo tài khoản Customer mẫu
INSERT INTO Users (Username, PasswordHash, Role, Provider, Status)
VALUES ('khai', '123456', 'Customer', 'Local', 1);

DECLARE @KhaiUserId INT = SCOPE_IDENTITY();

INSERT INTO UserProfiles (UserId, FullName, Email, Phone, Address)
VALUES (@KhaiUserId, N'Nguyễn Văn Khải', 'khai@gmail.com', '0901234567', N'Hà Nội');

-- Tạo sẵn giỏ hàng cho tài khoản Customer
-- (QUAN TRỌNG: Checkout sẽ báo lỗi 500 nếu User chưa có dòng nào trong bảng Carts)
INSERT INTO Carts (UserId, UpdatedAt)
VALUES (@KhaiUserId, GETDATE());

-- Thêm sản phẩm hoa quả mẫu
INSERT INTO Products (CategoryId, ProductName, Price, StockQuantity, Unit, Origin, QualityGrade, IsOrganic, IsImported, Sweetness, StorageCondition, FullDescription)
VALUES
    (1, N'Xoài cát Hòa Lộc', 85000, 100, N'kg', N'Tiền Giang', N'Loại 1', 0, 0, N'Rất ngọt', N'Để nơi thoáng mát, tránh ánh nắng trực tiếp', N'Xoài cát Hòa Lộc nổi tiếng với vị ngọt thanh, thịt vàng mịn và thơm đặc trưng.'),
    (1, N'Sầu riêng Monthong', 180000, 50, N'kg', N'Đắk Lắk', N'Premium', 0, 0, N'Ngọt béo', N'Bảo quản 2-5°C sau khi bóc', N'Sầu riêng Monthong ruột vàng ươm, cơm dày, hạt lép, mùi thơm nhẹ dễ chịu.'),
    (2, N'Táo Envy New Zealand', 95000, 80, N'kg', N'New Zealand', N'Premium', 0, 1, N'Ngọt vừa', N'Bảo quản ngăn mát tủ lạnh 2-8°C', N'Táo Envy vỏ đỏ đẹp, giòn ngọt, ít chua, nhập khẩu chính ngạch từ New Zealand.'),
    (2, N'Nho xanh không hạt Mỹ', 150000, 60, N'kg', N'California, Mỹ', N'Premium', 0, 1, N'Ngọt vừa', N'Bảo quản ngăn mát tủ lạnh', N'Nho xanh không hạt nhập khẩu Mỹ, quả to đều, vỏ mỏng, giòn và ngọt thanh.'),
    (3, N'Xoài sấy dẻo', 65000, 200, N'túi 200g', N'Việt Nam', N'Loại 1', 0, 0, N'Ngọt vừa', N'Nơi khô ráo thoáng mát, tránh ẩm', N'Xoài sấy dẻo từ xoài tươi chín tự nhiên, không chất bảo quản, giữ nguyên hương vị.'),
    (4, N'Giỏ hoa quả quà tặng Premium', 450000, 30, N'giỏ', N'Tổng hợp', N'Premium', 0, 0, N'Đa dạng', N'Sử dụng trong ngày', N'Giỏ quà sang trọng gồm các loại hoa quả nhập khẩu và nội địa cao cấp, phù hợp làm quà biếu.');

-- Bổ sung ảnh chính cho sản phẩm mẫu ban đầu
UPDATE Products
SET MainImage = CASE Id
    WHEN 1 THEN N'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=900&q=80'
    WHEN 2 THEN N'https://images.unsplash.com/photo-1596363505729-4190a9506133?auto=format&fit=crop&w=900&q=80'
    WHEN 3 THEN N'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=900&q=80'
    WHEN 4 THEN N'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=900&q=80'
    WHEN 5 THEN N'https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?auto=format&fit=crop&w=900&q=80'
    WHEN 6 THEN N'https://images.unsplash.com/photo-1519996529931-28324d5a630e?auto=format&fit=crop&w=900&q=80'
END
WHERE Id BETWEEN 1 AND 6;

-- Thêm nhiều sản phẩm hoa quả có ảnh chính
INSERT INTO Products
    (CategoryId, ProductName, Price, StockQuantity, MainImage, Unit, Origin, HarvestDate, ExpiryDate, WeightPerUnit, QualityGrade, StorageCondition, Sweetness, IsOrganic, IsImported, FullDescription, DiscountPrice, DiscountPercent, IsDiscount)
VALUES
    (1, N'Măng cụt Lái Thiêu', 120000, 70, N'https://images.pexels.com/photos/32842286/pexels-photo-32842286.jpeg', N'kg', N'Bình Dương', CAST(DATEADD(DAY, -2, GETDATE()) AS DATE), CAST(DATEADD(DAY, 5, GETDATE()) AS DATE), 0.080, N'Loại 1', N'Bảo quản nơi thoáng mát 18-22°C', N'Chua ngọt', 0, 0, N'Măng cụt vỏ tím sẫm, múi trắng, vị chua ngọt dịu và thơm mát.', NULL, NULL, 0),
    (1, N'Chôm chôm nhãn', 58000, 120, N'https://thuyanhfruits.com/wp-content/uploads/2021/02/unnamed.png', N'kg', N'Long An', CAST(DATEADD(DAY, -1, GETDATE()) AS DATE), CAST(DATEADD(DAY, 4, GETDATE()) AS DATE), 0.035, N'VietGAP', N'Để nơi thoáng mát, dùng sớm sau khi mua', N'Ngọt thanh', 0, 0, N'Chôm chôm nhãn trái đều, cơm dày, róc hạt, phù hợp ăn tươi hoặc làm món tráng miệng.', 52000, 10, 1),
    (1, N'Thanh long ruột đỏ', 42000, 150, N'https://images.unsplash.com/photo-1527325678964-54921661f888?auto=format&fit=crop&w=900&q=80', N'kg', N'Bình Thuận', CAST(DATEADD(DAY, -3, GETDATE()) AS DATE), CAST(DATEADD(DAY, 7, GETDATE()) AS DATE), 0.450, N'Loại 1', N'Bảo quản 8-12°C để giữ độ tươi', N'Ngọt nhẹ', 0, 0, N'Thanh long ruột đỏ màu sắc bắt mắt, giàu nước, thích hợp dùng trực tiếp hoặc xay sinh tố.', NULL, NULL, 0),
    (1, N'Bưởi da xanh Bến Tre', 72000, 90, N'https://images.unsplash.com/photo-1526318472351-c75fcf070305?auto=format&fit=crop&w=900&q=80', N'kg', N'Bến Tre', CAST(DATEADD(DAY, -5, GETDATE()) AS DATE), CAST(DATEADD(DAY, 14, GETDATE()) AS DATE), 1.200, N'Loại 1', N'Để nơi khô ráo, tránh nắng trực tiếp', N'Ngọt thanh', 0, 0, N'Bưởi da xanh tép hồng, mọng nước, ít hạt, vị ngọt thanh dễ ăn.', 65000, 10, 1),
    (1, N'Dừa xiêm Bến Tre', 25000, 180, N'https://images.unsplash.com/photo-1580984969071-a8da5656c2fb?auto=format&fit=crop&w=900&q=80', N'quả', N'Bến Tre', CAST(DATEADD(DAY, -2, GETDATE()) AS DATE), CAST(DATEADD(DAY, 8, GETDATE()) AS DATE), 1.000, N'Loại 1', N'Bảo quản mát, uống ngon hơn khi ướp lạnh', N'Ngọt mát', 0, 0, N'Dừa xiêm nước ngọt mát, cơm mềm, thích hợp giải khát hàng ngày.', NULL, NULL, 0),
    (1, N'Mít Thái siêu sớm', 78000, 60, N'https://images.unsplash.com/photo-1577234286642-fc512a5f8f11?auto=format&fit=crop&w=900&q=80', N'kg', N'Tiền Giang', CAST(DATEADD(DAY, -1, GETDATE()) AS DATE), CAST(DATEADD(DAY, 3, GETDATE()) AS DATE), 0.500, N'Loại 1', N'Bảo quản ngăn mát sau khi tách múi', N'Ngọt đậm', 0, 0, N'Mít Thái múi vàng, giòn, thơm, đóng hộp sạch tiện dùng.', NULL, NULL, 0),
    (1, N'Chuối cau chín cây', 35000, 110, N'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=900&q=80', N'nải', N'Đồng Nai', CAST(DATEADD(DAY, -1, GETDATE()) AS DATE), CAST(DATEADD(DAY, 5, GETDATE()) AS DATE), 1.200, N'Loại 1', N'Để nơi thoáng, không bọc kín', N'Ngọt thơm', 0, 0, N'Chuối cau chín tự nhiên, trái nhỏ vừa, thơm và ngọt, dùng tốt cho bữa phụ.', NULL, NULL, 0),
    (1, N'Đu đủ ruột đỏ', 39000, 95, N'https://images.unsplash.com/photo-1526318472351-c75fcf070305?auto=format&fit=crop&w=900&q=80', N'kg', N'Long An', CAST(DATEADD(DAY, -2, GETDATE()) AS DATE), CAST(DATEADD(DAY, 6, GETDATE()) AS DATE), 1.100, N'Loại 1', N'Bảo quản nơi mát, dùng sau khi chín vàng', N'Ngọt mềm', 0, 0, N'Đu đủ ruột đỏ chín tự nhiên, thịt mềm, ngọt, giàu vitamin.', NULL, NULL, 0),
    (2, N'Kiwi vàng New Zealand', 165000, 75, N'https://images.unsplash.com/photo-1585059895524-72359e06133a?auto=format&fit=crop&w=900&q=80', N'kg', N'New Zealand', CAST(DATEADD(DAY, -6, GETDATE()) AS DATE), CAST(DATEADD(DAY, 18, GETDATE()) AS DATE), 0.100, N'Premium', N'Bảo quản ngăn mát 2-8°C', N'Ngọt chua nhẹ', 0, 1, N'Kiwi vàng nhập khẩu, ruột vàng mọng nước, vị ngọt thanh và giàu vitamin C.', 149000, 10, 1),
    (2, N'Cherry Úc size 28', 420000, 35, N'https://images.unsplash.com/photo-1528821128474-27f963b062bf?auto=format&fit=crop&w=900&q=80', N'kg', N'Úc', CAST(DATEADD(DAY, -4, GETDATE()) AS DATE), CAST(DATEADD(DAY, 10, GETDATE()) AS DATE), 0.010, N'Premium', N'Bảo quản lạnh 0-4°C, dùng trong 3-5 ngày sau khi mở hộp', N'Ngọt đậm', 0, 1, N'Cherry Úc size lớn, quả chắc, màu đỏ sẫm, thích hợp làm quà tặng cao cấp.', NULL, NULL, 0),
    (2, N'Lê Hàn Quốc', 135000, 65, N'https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?auto=format&fit=crop&w=900&q=80', N'kg', N'Hàn Quốc', CAST(DATEADD(DAY, -7, GETDATE()) AS DATE), CAST(DATEADD(DAY, 20, GETDATE()) AS DATE), 0.450, N'Premium', N'Bảo quản ngăn mát tủ lạnh', N'Ngọt mát', 0, 1, N'Lê Hàn Quốc trái to, giòn nhiều nước, vị ngọt mát, phù hợp dùng tráng miệng.', NULL, NULL, 0),
    (2, N'Cam vàng Sunkist Mỹ', 98000, 100, N'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?auto=format&fit=crop&w=900&q=80', N'kg', N'California, Mỹ', CAST(DATEADD(DAY, -8, GETDATE()) AS DATE), CAST(DATEADD(DAY, 18, GETDATE()) AS DATE), 0.250, N'Premium', N'Bảo quản 4-8°C', N'Chua ngọt', 0, 1, N'Cam Sunkist vỏ vàng, mọng nước, dùng ăn trực tiếp hoặc ép nước đều ngon.', 89000, 9, 1),
    (2, N'Việt quất Chile', 260000, 45, N'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?auto=format&fit=crop&w=900&q=80', N'hộp 125g', N'Chile', CAST(DATEADD(DAY, -5, GETDATE()) AS DATE), CAST(DATEADD(DAY, 12, GETDATE()) AS DATE), 0.125, N'Premium', N'Bảo quản lạnh 0-4°C, rửa trước khi dùng', N'Chua ngọt', 0, 1, N'Việt quất tươi nhập khẩu, quả căng mọng, phù hợp ăn kèm sữa chua hoặc làm bánh.', NULL, NULL, 0),
    (2, N'Dâu tây Hàn Quốc', 210000, 55, N'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=900&q=80', N'hộp 330g', N'Hàn Quốc', CAST(DATEADD(DAY, -3, GETDATE()) AS DATE), CAST(DATEADD(DAY, 7, GETDATE()) AS DATE), 0.330, N'Premium', N'Bảo quản lạnh 0-4°C, dùng trong ngày sau khi mở hộp', N'Ngọt thơm', 0, 1, N'Dâu tây Hàn Quốc trái đều, đỏ đẹp, hương thơm nhẹ, thích hợp làm quà hoặc ăn tươi.', 189000, 10, 1),
    (2, N'Lựu Peru', 115000, 80, N'https://images.unsplash.com/photo-1541344999736-83eca272f6fc?auto=format&fit=crop&w=900&q=80', N'kg', N'Peru', CAST(DATEADD(DAY, -7, GETDATE()) AS DATE), CAST(DATEADD(DAY, 20, GETDATE()) AS DATE), 0.500, N'Premium', N'Bảo quản nơi mát hoặc ngăn mát tủ lạnh', N'Ngọt chua', 0, 1, N'Lựu Peru hạt đỏ mọng, nhiều nước, dùng ăn trực tiếp hoặc ép nước.', NULL, NULL, 0),
    (2, N'Nho đen Nam Phi', 175000, 58, N'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=900&q=80', N'kg', N'Nam Phi', CAST(DATEADD(DAY, -5, GETDATE()) AS DATE), CAST(DATEADD(DAY, 14, GETDATE()) AS DATE), 0.010, N'Premium', N'Bảo quản lạnh 2-8°C', N'Ngọt đậm', 0, 1, N'Nho đen không hạt Nam Phi, quả chắc, vị ngọt đậm, vỏ mỏng dễ ăn.', NULL, NULL, 0),
    (3, N'Chuối sấy giòn', 52000, 180, N'https://images.unsplash.com/photo-1603052875302-d376b7c0638a?auto=format&fit=crop&w=900&q=80', N'túi 250g', N'Việt Nam', NULL, CAST(DATEADD(DAY, 180, GETDATE()) AS DATE), 0.250, N'Loại 1', N'Đậy kín sau khi mở, tránh ẩm', N'Ngọt nhẹ', 0, 0, N'Chuối sấy giòn lát mỏng, thơm, ít dầu, dùng làm món ăn vặt tiện lợi.', NULL, NULL, 0),
    (3, N'Vải sấy khô', 89000, 130, N'https://images.unsplash.com/photo-1615485925763-86786288908a?auto=format&fit=crop&w=900&q=80', N'túi 300g', N'Bắc Giang', NULL, CAST(DATEADD(DAY, 240, GETDATE()) AS DATE), 0.300, N'Loại 1', N'Bảo quản nơi khô ráo, tránh ánh nắng', N'Ngọt đậm', 0, 0, N'Vải sấy khô giữ vị ngọt tự nhiên, cùi dày, thích hợp pha trà hoặc ăn vặt.', 79000, 11, 1),
    (3, N'Mít sấy giòn', 72000, 160, N'https://images.unsplash.com/photo-1587132137056-bfbf0166836e?auto=format&fit=crop&w=900&q=80', N'túi 250g', N'Đồng Nai', NULL, CAST(DATEADD(DAY, 180, GETDATE()) AS DATE), 0.250, N'Loại 1', N'Đóng kín miệng túi sau khi mở', N'Ngọt thơm', 0, 0, N'Mít sấy giòn từ mít chín cây, màu vàng đẹp, giòn thơm tự nhiên.', NULL, NULL, 0),
    (3, N'Dứa sấy dẻo', 68000, 140, N'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=900&q=80', N'túi 200g', N'Ninh Bình', NULL, CAST(DATEADD(DAY, 180, GETDATE()) AS DATE), 0.200, N'Loại 1', N'Bảo quản nơi khô ráo thoáng mát', N'Chua ngọt', 0, 0, N'Dứa sấy dẻo có vị chua ngọt cân bằng, thơm, phù hợp ăn nhẹ hoặc làm topping.', NULL, NULL, 0),
    (4, N'Combo trái cây văn phòng', 299000, 40, N'https://images.unsplash.com/photo-1610832958506-aa56368176cf?auto=format&fit=crop&w=900&q=80', N'combo', N'Tổng hợp', CAST(GETDATE() AS DATE), CAST(DATEADD(DAY, 3, GETDATE()) AS DATE), 3.000, N'Tiêu chuẩn', N'Bảo quản ngăn mát, dùng trong 2-3 ngày', N'Đa dạng', 0, 0, N'Combo gồm táo, nho, cam, chuối và trái cây theo mùa, phù hợp cho văn phòng 5-7 người.', 269000, 10, 1),
    (4, N'Combo eat clean 7 ngày', 520000, 25, N'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=900&q=80', N'combo', N'Tổng hợp', CAST(GETDATE() AS DATE), CAST(DATEADD(DAY, 5, GETDATE()) AS DATE), 5.000, N'Tiêu chuẩn', N'Bảo quản lạnh theo từng phần', N'Đa dạng', 0, 0, N'Combo trái cây ít ngọt, giàu chất xơ, chia phần tiện lợi cho thực đơn eat clean trong tuần.', NULL, NULL, 0),
    (4, N'Giỏ quà sức khỏe', 690000, 22, N'https://images.unsplash.com/photo-1519996529931-28324d5a630e?auto=format&fit=crop&w=900&q=80', N'giỏ', N'Tổng hợp', CAST(GETDATE() AS DATE), CAST(DATEADD(DAY, 4, GETDATE()) AS DATE), 4.500, N'Premium', N'Bảo quản nơi mát, giao trong ngày', N'Đa dạng', 0, 0, N'Giỏ quà gồm trái cây nhập khẩu, trái cây nội địa cao cấp và thiệp chúc mừng.', NULL, NULL, 0),
    (4, N'Set trái cây cắt sẵn', 79000, 80, N'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=900&q=80', N'hộp 500g', N'Tổng hợp', CAST(GETDATE() AS DATE), CAST(DATEADD(DAY, 1, GETDATE()) AS DATE), 0.500, N'Tươi mới', N'Bảo quản lạnh 0-4°C, dùng trong ngày', N'Đa dạng', 0, 0, N'Set trái cây cắt sẵn gồm nhiều loại theo mùa, đóng hộp sạch, tiện dùng ngay.', NULL, NULL, 0);

-- Thêm album ảnh cho sản phẩm
INSERT INTO ProductImages (ProductId, ImageUrl, IsDefault)
VALUES
    (1, N'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=900&q=80', 1),
    (1, N'https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?auto=format&fit=crop&w=900&q=80', 0),
    (2, N'https://images.unsplash.com/photo-1596363505729-4190a9506133?auto=format&fit=crop&w=900&q=80', 1),
    (2, N'https://images.unsplash.com/photo-1577234286642-fc512a5f8f11?auto=format&fit=crop&w=900&q=80', 0),
    (3, N'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=900&q=80', 1),
    (3, N'https://images.unsplash.com/photo-1570913149827-d2ac84ab3f9a?auto=format&fit=crop&w=900&q=80', 0),
    (4, N'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=900&q=80', 1),
    (4, N'https://images.unsplash.com/photo-1596363505729-4190a9506133?auto=format&fit=crop&w=900&q=80', 0),
    (5, N'https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?auto=format&fit=crop&w=900&q=80', 1),
    (5, N'https://images.unsplash.com/photo-1605027990121-cbae9e0642df?auto=format&fit=crop&w=900&q=80', 0),
    (6, N'https://images.unsplash.com/photo-1519996529931-28324d5a630e?auto=format&fit=crop&w=900&q=80', 1),
    (6, N'https://images.unsplash.com/photo-1610832958506-aa56368176cf?auto=format&fit=crop&w=900&q=80', 0),
    (7, N'https://images.unsplash.com/photo-1590005176489-db2371468628?auto=format&fit=crop&w=900&q=80', 1),
    (7, N'https://images.unsplash.com/photo-1629828874514-df7686b2f81c?auto=format&fit=crop&w=900&q=80', 0),
    (8, N'https://images.unsplash.com/photo-1562967916-eb82221dfb92?auto=format&fit=crop&w=900&q=80', 1),
    (8, N'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=900&q=80', 0),
    (9, N'https://images.unsplash.com/photo-1527325678964-54921661f888?auto=format&fit=crop&w=900&q=80', 1),
    (9, N'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=900&q=80', 0),
    (10, N'https://images.unsplash.com/photo-1526318472351-c75fcf070305?auto=format&fit=crop&w=900&q=80', 1),
    (10, N'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?auto=format&fit=crop&w=900&q=80', 0),
    (11, N'https://images.unsplash.com/photo-1580984969071-a8da5656c2fb?auto=format&fit=crop&w=900&q=80', 1),
    (11, N'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=900&q=80', 0),
    (12, N'https://images.unsplash.com/photo-1577234286642-fc512a5f8f11?auto=format&fit=crop&w=900&q=80', 1),
    (12, N'https://images.unsplash.com/photo-1587132137056-bfbf0166836e?auto=format&fit=crop&w=900&q=80', 0),
    (13, N'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=900&q=80', 1),
    (13, N'https://images.unsplash.com/photo-1603052875302-d376b7c0638a?auto=format&fit=crop&w=900&q=80', 0),
    (14, N'https://images.unsplash.com/photo-1526318472351-c75fcf070305?auto=format&fit=crop&w=900&q=80', 1),
    (14, N'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=900&q=80', 0),
    (15, N'https://images.unsplash.com/photo-1585059895524-72359e06133a?auto=format&fit=crop&w=900&q=80', 1),
    (15, N'https://images.unsplash.com/photo-1585059895524-72359e06133a?auto=format&fit=crop&w=1200&q=80', 0),
    (16, N'https://images.unsplash.com/photo-1528821128474-27f963b062bf?auto=format&fit=crop&w=900&q=80', 1),
    (16, N'https://images.unsplash.com/photo-1615485925763-86786288908a?auto=format&fit=crop&w=900&q=80', 0),
    (17, N'https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?auto=format&fit=crop&w=900&q=80', 1),
    (17, N'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=900&q=80', 0),
    (18, N'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?auto=format&fit=crop&w=900&q=80', 1),
    (18, N'https://images.unsplash.com/photo-1597714026720-8f74c62310ba?auto=format&fit=crop&w=900&q=80', 0),
    (19, N'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?auto=format&fit=crop&w=900&q=80', 1),
    (19, N'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=900&q=80', 0),
    (20, N'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=900&q=80', 1),
    (20, N'https://images.unsplash.com/photo-1518635017498-87f514b751ba?auto=format&fit=crop&w=900&q=80', 0),
    (21, N'https://images.unsplash.com/photo-1541344999736-83eca272f6fc?auto=format&fit=crop&w=900&q=80', 1),
    (21, N'https://images.unsplash.com/photo-1610832958506-aa56368176cf?auto=format&fit=crop&w=900&q=80', 0),
    (22, N'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=900&q=80', 1),
    (22, N'https://images.unsplash.com/photo-1596363505729-4190a9506133?auto=format&fit=crop&w=900&q=80', 0),
    (23, N'https://images.unsplash.com/photo-1603052875302-d376b7c0638a?auto=format&fit=crop&w=900&q=80', 1),
    (23, N'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=900&q=80', 0),
    (24, N'https://images.unsplash.com/photo-1615485925763-86786288908a?auto=format&fit=crop&w=900&q=80', 1),
    (24, N'https://images.unsplash.com/photo-1528821128474-27f963b062bf?auto=format&fit=crop&w=900&q=80', 0),
    (25, N'https://images.unsplash.com/photo-1587132137056-bfbf0166836e?auto=format&fit=crop&w=900&q=80', 1),
    (25, N'https://images.unsplash.com/photo-1577234286642-fc512a5f8f11?auto=format&fit=crop&w=900&q=80', 0),
    (26, N'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=900&q=80', 1),
    (26, N'https://images.unsplash.com/photo-1605027990121-cbae9e0642df?auto=format&fit=crop&w=900&q=80', 0),
    (27, N'https://images.unsplash.com/photo-1610832958506-aa56368176cf?auto=format&fit=crop&w=900&q=80', 1),
    (27, N'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=900&q=80', 0),
    (28, N'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=900&q=80', 1),
    (28, N'https://images.unsplash.com/photo-1519996529931-28324d5a630e?auto=format&fit=crop&w=900&q=80', 0),
    (29, N'https://images.unsplash.com/photo-1519996529931-28324d5a630e?auto=format&fit=crop&w=900&q=80', 1),
    (29, N'https://images.unsplash.com/photo-1610832958506-aa56368176cf?auto=format&fit=crop&w=900&q=80', 0),
    (30, N'https://images.unsplash.com/photo-1490474418585-ba9bad8fd0ea?auto=format&fit=crop&w=900&q=80', 1),
    (30, N'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=900&q=80', 0);

-- Bổ sung ảnh đại diện cho tài khoản mẫu ban đầu
UPDATE UserProfiles
SET Avatar = CASE UserId
    WHEN 1 THEN N'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=300&q=80'
    WHEN 2 THEN N'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=300&q=80'
END
WHERE UserId IN (1, 2);

-- Thêm tài khoản nhân viên và khách hàng mẫu
INSERT INTO Users (Username, PasswordHash, Role, Provider, Status)
VALUES ('staff_linh', '123456', 'Staff', 'Local', 1);
DECLARE @LinhUserId INT = SCOPE_IDENTITY();
INSERT INTO UserProfiles (UserId, FullName, Email, Phone, Address, Avatar, BirthDate)
VALUES (@LinhUserId, N'Trần Thị Mỹ Linh', 'linh.staff@manafruit.com', '0911222333', N'Quận 1, TP. Hồ Chí Minh', N'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=300&q=80', '1998-03-15');

INSERT INTO Users (Username, PasswordHash, Role, Provider, Status)
VALUES ('minhanh', '123456', 'Customer', 'Local', 1);
DECLARE @MinhAnhUserId INT = SCOPE_IDENTITY();
INSERT INTO UserProfiles (UserId, FullName, Email, Phone, Address, Avatar, BirthDate)
VALUES (@MinhAnhUserId, N'Lê Minh Anh', 'minhanh@gmail.com', '0934567890', N'Cầu Giấy, Hà Nội', N'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80', '2000-09-21');

INSERT INTO Users (Username, PasswordHash, Role, Provider, Status)
VALUES ('hoangnam', '123456', 'Customer', 'Local', 1);
DECLARE @HoangNamUserId INT = SCOPE_IDENTITY();
INSERT INTO UserProfiles (UserId, FullName, Email, Phone, Address, Avatar, BirthDate)
VALUES (@HoangNamUserId, N'Phạm Hoàng Nam', 'hoangnam@gmail.com', '0978123456', N'Hải Châu, Đà Nẵng', N'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=80', '1995-11-08');

INSERT INTO Users (Username, PasswordHash, Role, Provider, Status)
VALUES ('thuyduong', '123456', 'Customer', 'Local', 1);
DECLARE @ThuyDuongUserId INT = SCOPE_IDENTITY();
INSERT INTO UserProfiles (UserId, FullName, Email, Phone, Address, Avatar, BirthDate)
VALUES (@ThuyDuongUserId, N'Ngô Thùy Dương', 'thuyduong@gmail.com', '0987654321', N'Ninh Kiều, Cần Thơ', N'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=300&q=80', '1997-06-02');

-- Tạo giỏ hàng và sản phẩm trong giỏ cho khách hàng mẫu
INSERT INTO Carts (UserId, UpdatedAt)
VALUES
    (@MinhAnhUserId, GETDATE()),
    (@HoangNamUserId, GETDATE()),
    (@ThuyDuongUserId, GETDATE());

INSERT INTO CartItems (CartId, ProductId, Quantity, AddedDate)
VALUES
    ((SELECT Id FROM Carts WHERE UserId = @KhaiUserId), 3, 1.000, DATEADD(HOUR, -5, GETDATE())),
    ((SELECT Id FROM Carts WHERE UserId = @KhaiUserId), 15, 0.500, DATEADD(HOUR, -4, GETDATE())),
    ((SELECT Id FROM Carts WHERE UserId = @MinhAnhUserId), 20, 2.000, DATEADD(HOUR, -3, GETDATE())),
    ((SELECT Id FROM Carts WHERE UserId = @MinhAnhUserId), 27, 1.000, DATEADD(HOUR, -2, GETDATE())),
    ((SELECT Id FROM Carts WHERE UserId = @HoangNamUserId), 11, 4.000, DATEADD(HOUR, -6, GETDATE())),
    ((SELECT Id FROM Carts WHERE UserId = @HoangNamUserId), 18, 1.500, DATEADD(HOUR, -1, GETDATE())),
    ((SELECT Id FROM Carts WHERE UserId = @ThuyDuongUserId), 30, 2.000, DATEADD(MINUTE, -40, GETDATE())),
    ((SELECT Id FROM Carts WHERE UserId = @ThuyDuongUserId), 24, 1.000, DATEADD(MINUTE, -20, GETDATE()));

-- Thêm đơn hàng mẫu
INSERT INTO Orders (UserId, OrderDate, FullName, PhoneNumber, Address, Note, TotalAmount, Status, DeliveredDate)
VALUES (@KhaiUserId, DATEADD(DAY, -3, GETDATE()), N'Nguyễn Văn Khải', '0901234567', N'Hà Nội', N'Giao giờ hành chính', 399000, N'Đã giao', DATEADD(DAY, -2, GETDATE()));
DECLARE @OrderKhaiId INT = SCOPE_IDENTITY();

INSERT INTO OrderDetails (OrderId, ProductId, Price, Quantity, Unit)
VALUES
    (@OrderKhaiId, 1, 85000, 2.000, N'kg'),
    (@OrderKhaiId, 18, 98000, 1.000, N'kg'),
    (@OrderKhaiId, 23, 52000, 1.000, N'túi 250g'),
    (@OrderKhaiId, 30, 79000, 1.000, N'hộp 500g');

INSERT INTO Payments (OrderId, PaymentMethod, Amount, Status, TransactionId, CreatedAt, PaidAt, Method, TxnRef, UpdatedAt, VnpTransactionNo)
VALUES (@OrderKhaiId, N'COD', 399000, N'Đã thanh toán', N'COD-KHAI-001', DATEADD(DAY, -3, GETDATE()), DATEADD(DAY, -2, GETDATE()), N'COD', N'COD-KHAI-001', DATEADD(DAY, -2, GETDATE()), NULL);

INSERT INTO Orders (UserId, OrderDate, FullName, PhoneNumber, Address, Note, TotalAmount, Status, DeliveredDate)
VALUES (@MinhAnhUserId, DATEADD(DAY, -1, GETDATE()), N'Lê Minh Anh', '0934567890', N'Cầu Giấy, Hà Nội', N'Gọi trước khi giao', 469000, N'Đang giao', NULL);
DECLARE @OrderMinhAnhId INT = SCOPE_IDENTITY();

INSERT INTO OrderDetails (OrderId, ProductId, Price, Quantity, Unit)
VALUES
    (@OrderMinhAnhId, 20, 189000, 1.000, N'hộp 330g'),
    (@OrderMinhAnhId, 15, 149000, 1.000, N'kg'),
    (@OrderMinhAnhId, 24, 79000, 1.000, N'túi 300g'),
    (@OrderMinhAnhId, 23, 52000, 1.000, N'túi 250g');

INSERT INTO Payments (OrderId, PaymentMethod, Amount, Status, TransactionId, CreatedAt, PaidAt, Method, TxnRef, UpdatedAt, VnpTransactionNo)
VALUES (@OrderMinhAnhId, N'VNPay', 469000, N'Đã thanh toán', N'VNP-MINHANH-001', DATEADD(DAY, -1, GETDATE()), DATEADD(DAY, -1, GETDATE()), N'VNPay', N'VNP-MINHANH-001', DATEADD(DAY, -1, GETDATE()), N'145236987');

INSERT INTO Orders (UserId, OrderDate, FullName, PhoneNumber, Address, Note, TotalAmount, Status, DeliveredDate)
VALUES (@HoangNamUserId, GETDATE(), N'Phạm Hoàng Nam', '0978123456', N'Hải Châu, Đà Nẵng', N'Ưu tiên trái cây ít chua', 690000, N'Chờ xác nhận', NULL);
DECLARE @OrderHoangNamId INT = SCOPE_IDENTITY();

INSERT INTO OrderDetails (OrderId, ProductId, Price, Quantity, Unit)
VALUES
    (@OrderHoangNamId, 29, 690000, 1.000, N'giỏ');

INSERT INTO Payments (OrderId, PaymentMethod, Amount, Status, TransactionId, CreatedAt, PaidAt, Method, TxnRef, UpdatedAt, VnpTransactionNo)
VALUES (@OrderHoangNamId, N'COD', 690000, N'Chưa thanh toán', N'COD-HOANGNAM-001', GETDATE(), NULL, N'COD', N'COD-HOANGNAM-001', GETDATE(), NULL);

-- Thêm hội thoại chat mẫu
INSERT INTO Conversations (UserId, GuestSessionId, CreatedAt, IsClosed)
VALUES
    (@KhaiUserId, NULL, DATEADD(DAY, -2, GETDATE()), 1),
    (@MinhAnhUserId, NULL, DATEADD(HOUR, -6, GETDATE()), 0),
    (NULL, 'guest-session-001', DATEADD(HOUR, -1, GETDATE()), 0);

INSERT INTO Messages (ConversationId, SenderType, SenderId, MessageText, IsRead, CreatedAt)
VALUES
    (1, N'Customer', @KhaiUserId, N'Shop còn xoài cát Hòa Lộc loại 1 không?', 1, DATEADD(DAY, -2, GETDATE())),
    (1, N'Staff', @LinhUserId, N'Dạ còn anh, hôm nay xoài mới về rất đẹp ạ.', 1, DATEADD(DAY, -2, DATEADD(MINUTE, 5, GETDATE()))),
    (2, N'Customer', @MinhAnhUserId, N'Đơn VNPay của em đã thanh toán chưa shop?', 1, DATEADD(HOUR, -6, GETDATE())),
    (2, N'Staff', @LinhUserId, N'Dạ shop đã nhận thanh toán và đang chuẩn bị giao ạ.', 0, DATEADD(HOUR, -5, GETDATE())),
    (3, N'Guest', NULL, N'Cho mình hỏi giỏ quà sức khỏe có giao trong hôm nay không?', 0, DATEADD(HOUR, -1, GETDATE()));
