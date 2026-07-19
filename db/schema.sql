-- Create Database
USE master;
GO

IF EXISTS (SELECT * FROM sys.databases WHERE name = 'PreschoolKitchen')
BEGIN
    ALTER DATABASE PreschoolKitchen SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PreschoolKitchen;
END
GO

CREATE DATABASE PreschoolKitchen;
GO

USE PreschoolKitchen;
GO

-- 1. Users Table
CREATE TABLE Users (
    userID INT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    fullName NVARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('Admin', 'Manager', 'Teacher', 'KitchenStaff', 'Parent'))
);

-- 2. AgeGroups Table (Nhà trẻ / Mẫu giáo)
CREATE TABLE AgeGroups (
    groupID INT IDENTITY(1,1) PRIMARY KEY,
    groupName NVARCHAR(100) UNIQUE NOT NULL,
    description NVARCHAR(255)
);

-- 3. Meals Table (Bữa sáng, Bữa phụ, Bữa trưa, Bữa xế...)
CREATE TABLE Meals (
    mealID INT IDENTITY(1,1) PRIMARY KEY,
    mealName NVARCHAR(100) UNIQUE NOT NULL,
    mealTime VARCHAR(20) -- e.g., '07:30', '10:30'
);

-- 4. Dishes Table
CREATE TABLE Dishes (
    dishID INT IDENTITY(1,1) PRIMARY KEY,
    dishName NVARCHAR(100) UNIQUE NOT NULL,
    description NVARCHAR(255)
);

-- 5. WeeklyMenus Table
CREATE TABLE WeeklyMenus (
    menuID INT IDENTITY(1,1) PRIMARY KEY,
    weekStartDate DATE NOT NULL, -- Monday of the week
    groupID INT FOREIGN KEY REFERENCES AgeGroups(groupID) ON DELETE CASCADE,
    description NVARCHAR(255),
    CONSTRAINT UC_WeeklyMenu UNIQUE (weekStartDate, groupID)
);

-- 6. MenuDetails Table (Dishes per meal per day)
CREATE TABLE MenuDetails (
    detailID INT IDENTITY(1,1) PRIMARY KEY,
    menuID INT FOREIGN KEY REFERENCES WeeklyMenus(menuID) ON DELETE CASCADE,
    dayOfWeek INT NOT NULL CHECK (dayOfWeek BETWEEN 2 AND 6), -- 2: Mon, 3: Tue, 4: Wed, 5: Thu, 6: Fri
    mealID INT FOREIGN KEY REFERENCES Meals(mealID) ON DELETE CASCADE,
    dishID INT FOREIGN KEY REFERENCES Dishes(dishID) ON DELETE CASCADE,
    CONSTRAINT UC_MenuDetail UNIQUE (menuID, dayOfWeek, mealID, dishID)
);

-- 7. Classes Table
CREATE TABLE Classes (
    classID INT IDENTITY(1,1) PRIMARY KEY,
    className NVARCHAR(100) UNIQUE NOT NULL,
    groupID INT FOREIGN KEY REFERENCES AgeGroups(groupID) ON DELETE CASCADE
);

-- 8. Students Table
CREATE TABLE Students (
    studentID INT IDENTITY(1,1) PRIMARY KEY,
    studentName NVARCHAR(100) NOT NULL,
    classID INT FOREIGN KEY REFERENCES Classes(classID) ON DELETE CASCADE,
    parentID INT FOREIGN KEY REFERENCES Users(userID) ON DELETE SET NULL
);

-- 9. Attendance Table (Daily Portions)
CREATE TABLE Attendance (
    attendanceID INT IDENTITY(1,1) PRIMARY KEY,
    date DATE NOT NULL,
    studentID INT FOREIGN KEY REFERENCES Students(studentID) ON DELETE CASCADE,
    isAbsent BIT NOT NULL DEFAULT 0, -- 0: Present, 1: Absent
    isExcused BIT NOT NULL DEFAULT 0, -- 0: Unexcused (charged), 1: Excused before 7 AM (free)
    reportedAt DATETIME,
    reportedBy INT FOREIGN KEY REFERENCES Users(userID)
);

-- 10. Ingredients Table (Raw materials)
CREATE TABLE Ingredients (
    ingredientID INT IDENTITY(1,1) PRIMARY KEY,
    ingredientName NVARCHAR(100) UNIQUE NOT NULL,
    unit NVARCHAR(20) NOT NULL, -- e.g., kg, gam, lít, hộp, quả
    stockQty DECIMAL(10,2) NOT NULL DEFAULT 0,
    pricePerUnit DECIMAL(10,2) NOT NULL DEFAULT 0
);

-- 11. Recipes Table (Dish recipes per portion)
CREATE TABLE Recipes (
    recipeID INT IDENTITY(1,1) PRIMARY KEY,
    dishID INT FOREIGN KEY REFERENCES Dishes(dishID) ON DELETE CASCADE,
    ingredientID INT FOREIGN KEY REFERENCES Ingredients(ingredientID) ON DELETE CASCADE,
    qtyPerServing DECIMAL(10,3) NOT NULL, -- Quantity per single child portion
    CONSTRAINT UC_Recipe UNIQUE (dishID, ingredientID)
);

-- 12. IngredientImports Table (Inventory incoming logs)
CREATE TABLE IngredientImports (
    importID INT IDENTITY(1,1) PRIMARY KEY,
    ingredientID INT FOREIGN KEY REFERENCES Ingredients(ingredientID) ON DELETE CASCADE,
    importDate DATE NOT NULL,
    quantity DECIMAL(10,2) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

-- 13. DailyConsumption Table (Kitchen usage logs)
CREATE TABLE DailyConsumption (
    consumptionID INT IDENTITY(1,1) PRIMARY KEY,
    date DATE NOT NULL,
    ingredientID INT FOREIGN KEY REFERENCES Ingredients(ingredientID) ON DELETE CASCADE,
    estimatedQty DECIMAL(10,2) NOT NULL,
    actualQtyUsed DECIMAL(10,2) NOT NULL,
    CONSTRAINT UC_DailyConsumption UNIQUE (date, ingredientID)
);

-- ==========================================
-- INSERT SEED DATA
-- ==========================================

-- Insert Users
INSERT INTO Users (username, password, fullName, role) VALUES
('admin', 'admin123', N'Nguyễn Trọng Nhân (Admin)', 'Admin'),
('manager', 'manager123', N'Trần Thị Mai (Quản lý)', 'Manager'),
('teacher', 'teacher123', N'Phạm Thu Hương (Giáo viên)', 'Teacher'),
('kitchen', 'kitchen123', N'Lê Văn Tám (Nhân viên Bếp)', 'KitchenStaff'),
('parent', 'parent123', N'Nguyễn Văn Hải (Phụ huynh)', 'Parent');

-- Insert AgeGroups
INSERT INTO AgeGroups (groupName, description) VALUES
(N'Nhà trẻ (12 - 36 tháng)', N'Thực đơn mềm, xay nhuyễn, dễ nuốt, bổ sung dinh dưỡng'),
(N'Mẫu giáo (3 - 6 tuổi)', N'Thực đơn phong phú, thức ăn thái nhỏ, đầy đủ năng lượng cho trẻ hoạt động');

-- Insert Meals
INSERT INTO Meals (mealName, mealTime) VALUES
(N'Bữa sáng', '07:30'),
(N'Bữa phụ sáng', '09:30'),
(N'Bữa trưa', '11:00'),
(N'Bữa xế chiều', '14:30');

-- Insert Dishes
INSERT INTO Dishes (dishName, description) VALUES
(N'Cháo thịt bằm bí đỏ', N'Cháo dinh dưỡng thịt lợn băm và bí đỏ nhuyễn'),
(N'Súp gà ngô ngọt', N'Súp lườn gà xé sợi nấu ngô ngọt và nấm hương'),
(N'Sữa hạt óc chó', N'Sữa hạt tự làm thơm ngon, giàu Omega-3'),
(N'Bún mọc thịt heo', N'Bún nước xương hầm ăn kèm mọc heo mềm'),
(N'Cơm tám thơm', N'Cơm trắng dẻo thơm từ gạo tám'),
(N'Thịt lợn rim nấm', N'Thịt nạc vai thái nhỏ rim nấm hương ngọt ngào'),
(N'Cá hồi áp chảo sốt bơ tỏi', N'Cá hồi fillet áp chảo sốt bơ chanh tỏi nhẹ nhàng'),
(N'Canh rau cải nấu thịt băm', N'Canh cải ngọt nấu với thịt nạc băm'),
(N'Canh bí sườn heo', N'Canh bí xanh hầm xương sườn heo ngọt nước'),
(N'Sữa chua trái cây', N'Sữa chua lên men tự nhiên kèm trái cây cắt nhỏ'),
(N'Bánh bông lan trứng muối', N'Bánh bông lan nướng mềm kèm phô mai ngọt'),
(N'Phở bò mềm', N'Phở nước xương bò hầm lát thịt mỏng mềm'),
(N'Cháo cá hồi súp lơ', N'Cháo cá hồi tươi băm nhỏ hầm với súp lơ xanh'),
(N'Thịt kho trứng cút', N'Thịt ba chỉ thái hạt lựu kho nhừ cùng trứng cút');

-- Seed Weekly Menu
INSERT INTO WeeklyMenus (weekStartDate, groupID, description) VALUES
('2026-07-20', 1, N'Thực đơn tuần 4 tháng 7 - Lớp Nhà trẻ'),
('2026-07-20', 2, N'Thực đơn tuần 4 tháng 7 - Lớp Mẫu giáo');

-- Menu Details (Lớp Nhà trẻ)
INSERT INTO MenuDetails (menuID, dayOfWeek, mealID, dishID) VALUES
(1, 2, 1, 1), (1, 2, 2, 3), (1, 2, 3, 5), (1, 2, 3, 6), (1, 2, 3, 8), (1, 2, 4, 10),
(1, 3, 1, 13), (1, 3, 2, 3), (1, 3, 3, 5), (1, 3, 3, 14), (1, 3, 3, 9), (1, 3, 4, 11),
(1, 4, 1, 2), (1, 4, 2, 3), (1, 4, 3, 5), (1, 4, 3, 6), (1, 4, 3, 8), (1, 4, 4, 10),
(1, 5, 1, 1), (1, 5, 2, 3), (1, 5, 3, 5), (1, 5, 3, 14), (1, 5, 3, 9), (1, 5, 4, 11),
(1, 6, 1, 13), (1, 6, 2, 3), (1, 6, 3, 5), (1, 6, 3, 6), (1, 6, 3, 8), (1, 6, 4, 10);

-- Menu Details (Lớp Mẫu giáo)
INSERT INTO MenuDetails (menuID, dayOfWeek, mealID, dishID) VALUES
(2, 2, 1, 4), (2, 2, 2, 3), (2, 2, 3, 5), (2, 2, 3, 7), (2, 2, 3, 8), (2, 2, 4, 10),
(2, 3, 1, 12), (2, 3, 2, 3), (2, 3, 3, 5), (2, 3, 3, 14), (2, 3, 3, 9), (2, 3, 4, 11),
(2, 4, 1, 4), (2, 4, 2, 3), (2, 4, 3, 5), (2, 4, 3, 7), (2, 4, 3, 8), (2, 4, 4, 10),
(2, 5, 1, 12), (2, 5, 2, 3), (2, 5, 3, 5), (2, 5, 3, 14), (2, 5, 3, 9), (2, 5, 4, 11),
(2, 6, 1, 4), (2, 6, 2, 3), (2, 6, 3, 5), (2, 6, 3, 7), (2, 6, 3, 8), (2, 6, 4, 10);

-- Insert Classes
INSERT INTO Classes (className, groupID) VALUES
(N'Lớp Mầm 1 (Mẫu giáo)', 2),
(N'Lớp Chồi 1 (Mẫu giáo)', 2),
(N'Lớp Nhà trẻ 1 (Nhà trẻ)', 1);

-- Insert Students
-- Assign child "Nguyễn Văn An" to parent ID 5 (username 'parent')
INSERT INTO Students (studentName, classID, parentID) VALUES
(N'Nguyễn Văn An', 1, 5),
(N'Phạm Gia Bảo', 3, 5), -- Parent also has a younger child in Nursery
(N'Lê Minh Khôi', 3, NULL),
(N'Đỗ Minh Anh', 1, NULL),
(N'Nguyễn Hoàng Long', 1, NULL),
(N'Vũ Minh Tuấn', 2, NULL),
(N'Lê Quỳnh Chi', 2, NULL);

-- Insert Raw Ingredients
INSERT INTO Ingredients (ingredientName, unit, stockQty, pricePerUnit) VALUES
(N'Gạo tám thơm', N'kg', 120.00, 18000.00),
(N'Thịt heo nạc dăm', N'kg', 45.00, 130000.00),
(N'Thịt heo ba chỉ', N'kg', 30.00, 140000.00),
(N'Cá hồi fillet', N'kg', 15.00, 320000.00),
(N'Ngô ngọt tách hạt', N'kg', 25.00, 45000.00),
(N'Bí đỏ hồ lô', N'kg', 30.00, 25000.00),
(N'Rau cải ngọt', N'kg', 20.00, 15000.00),
(N'Bí xanh', N'kg', 20.00, 18000.00),
(N'Trứng cút', N'quả', 500.00, 1000.00),
(N'Sữa chua Đà Lạt', N'hộp', 150.00, 6500.00),
(N'Sữa hạt óc chó', N'lít', 40.00, 30000.00),
(N'Bột mì hữu cơ', N'kg', 10.00, 40000.00),
(N'Thịt bò fillet', N'kg', 12.00, 280000.00),
(N'Xương ống heo', N'kg', 25.00, 50000.00);

-- Insert Recipe Ingredients per Serving Portion (Child portion)
-- Quantity is in kg, or count (quả, hộp, lít)
-- Dish 1: Cháo thịt bằm bí đỏ
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(1, 1, 0.040), -- Gạo tám thơm (40g)
(1, 2, 0.025), -- Thịt heo nạc (25g)
(1, 6, 0.035); -- Bí đỏ (35g)

-- Dish 2: Súp gà ngô ngọt
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(2, 5, 0.030), -- Ngô ngọt (30g)
(2, 2, 0.025); -- Thịt nạc (thịt gà/heo thế) (25g)

-- Dish 3: Sữa hạt óc chó
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(3, 11, 0.150); -- Sữa hạt (150ml)

-- Dish 4: Bún mọc thịt heo
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(4, 2, 0.040), -- Thịt heo nạc dăm (mọc) (40g)
(4, 14, 0.080); -- Xương ống heo (nước lèo) (80g)

-- Dish 5: Cơm tám thơm
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(5, 1, 0.060); -- Gạo tám thơm (60g)

-- Dish 6: Thịt lợn rim nấm
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(6, 2, 0.050); -- Thịt nạc dăm (50g)

-- Dish 7: Cá hồi áp chảo
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(7, 4, 0.045); -- Cá hồi (45g)

-- Dish 8: Canh cải nấu thịt băm
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(8, 7, 0.030), -- Rau cải (30g)
(8, 2, 0.010); -- Thịt nạc (10g)

-- Dish 9: Canh bí sườn heo
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(9, 8, 0.040), -- Bí xanh (40g)
(9, 14, 0.030); -- Xương ống heo (30g)

-- Dish 10: Sữa chua trái cây
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(10, 10, 1.000); -- Sữa chua (1 hộp)

-- Dish 14: Thịt kho trứng cút
INSERT INTO Recipes (dishID, ingredientID, qtyPerServing) VALUES
(14, 3, 0.050), -- Thịt ba chỉ (50g)
(14, 9, 2.000); -- Trứng cút (2 quả)

-- Seed default attendance for today (Monday July 20th, 2026)
-- studentID 1 (Nguyễn Văn An) present, 2 (Phạm Gia Bảo) absent reported before 7:00 AM (excused)
INSERT INTO Attendance (date, studentID, isAbsent, isExcused, reportedAt, reportedBy) VALUES
('2026-07-20', 2, 1, 1, '2026-07-20 06:15:00', 5), -- Phạm Gia Bảo báo nghỉ lúc 6h15 sáng (Hợp lệ)
('2026-07-20', 3, 1, 0, '2026-07-20 08:30:00', 3); -- Lê Minh Khôi giáo viên báo nghỉ lúc 8h30 sáng (Muộn)
