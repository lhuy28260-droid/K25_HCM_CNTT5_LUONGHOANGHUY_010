CREATE DATABASE IF NOT EXISTS System_ManagerContract;
USE System_ManagerContract;

-- THONG TIN KH
-- CÁC GÓI BẢO HIỂM
-- HỢP ĐỒNG BẢO HIỂM
-- YÊU CẦU BỒI THƯỜNG
-- NHẬT KÝ XỬ LÝ BỒI THƯỜNG

-- 1 KH - N Contracts
-- 1 Contracts - 1 gói bảo hiểm cụ thể
-- khi có sự cố khách hàng gửi yêu cầu bồi thường
 -- --> System ghi nhan lich sử hồ sơ 
 -- khi yeu cầu được duyệt tự động ghi log
 DROP TABLE IF  EXISTS Customers;
 DROP TABLE IF  EXISTS Insurance_Packages;
 DROP TABLE IF  EXISTS Policies;
 DROP TABLE IF  EXISTS Claims;
 DROP TABLE IF  EXISTS Claim_Processing_Log;
 
 
CREATE TABLE Customers (
	customer_id VARCHAR(10) PRIMARY KEY ,
    full_name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(50) NOT NULL,
    join_date DATETIME NOT NULL DEFAULT  CURRENT_TIMESTAMP
);

CREATE TABLE Insurance_Packages (
	package_id VARCHAR(10) PRIMARY KEY ,
    package_name VARCHAR(200) NOT NULL,
	max_limit DECIMAL(15,2) NOT NULL CHECK ( max_limit > 0),
    base_premium DECIMAL(15,2) NOT NULL , CHECK( base_premium > 0)
);

CREATE TABLE Policies (
	policy_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(10),
	FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
	package_id VARCHAR(10),
    FOREIGN KEY (package_id) REFERENCES Insurance_Packages(package_id),
    start_date DATETIME NOT NULL ,
    end_date DATETIME NOT NULL ,
    status varchar(250) NOT NULL DEFAULT 'Active'
);

CREATE TABLE Claims (
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10),
	FOREIGN KEY (policy_id) REFERENCES Policies(policy_id),
    claim_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    claim_amount DECIMAL(15,2) NOT NULL CHECK ( claim_amount > 0 ),
    status VARCHAR(20) NOT NULL DEFAULT 'Pending' 
);

CREATE TABLE Claim_Processing_Log (
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10) NOT NULL,
    CONSTRAINT fk_ClaimProcessingLog_Claims FOREIGN KEY (claim_id) REFERENCES Claims(claim_id),
    action_detail TEXT NOT NULL,
    recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processor VARCHAR(20) NOT NULL
);

INSERT INTO Customers( customer_ID , full_name , phone_number , email , join_date)
VALUES ('C001' , 'Nguyen Hoang Long' , '0901112223' , 'long.nh@gmail.com' , '2025-01-15'),
		('C002' , 'Tran Thi Kim Anh' , '0988877766' , 'anh.tk@yahoo.com' , '2024-03-10'),
        ('C003' , 'Le Hoang Nam' , '0903334445' , 'nam.lh@outlook.com' , '2025-05-20'),
        ('C004' , 'Pham Minh Duc' , '0355556667' , 'duc.pm@gmail.com' , '2025-08-12'),
        ('C005' , 'Hoang Thu Thao' , '0779998881' , 'thao.ht@gmail.com' , '2026-01-01');
INSERT INTO Insurance_Packages ( package_id , package_name , max_limit , base_premium)
VALUES ('PKG01' , 'Bảo hiểm Sức khỏe Gold' , 500000000, 5000000),
		('PKG02' , 'Bảo hiểm Ô tô Liberty' , 1000000000, 15000000),
        ('PKG03' , 'Bảo hiểm Nhân thọ An Bình' , 2000000000, 25000000),
        ('PKG04' , 'Bảo hiểm Du Lịch Quốc Tế' , 100000000, 1000000),
        ('PKG05' , 'Bảo hiểm Tai nạn 24/7' , 200000000, 2500000);
INSERT INTO Policies ( policy_id , customer_id , package_id , start_date , end_date , status )
VALUES ('POL101' , 'C001' , 'PKG01' , '2024-01-15' , '2025-01-15' , 'Expired'),
		('POL102' , 'C002' , 'PKG02' , '2024-03-10' , '2026-03-10' , 'Active'),
        ('POL103' , 'C003' , 'PKG03' , '2025-05-20' , '2035-05-20' , 'Active'),
        ('POL104' , 'C004' , 'PKG04' , '2025-08-12' , '2025-09-12' , 'Expired'),
        ('POL105' , 'C005' , 'PKG05' , '2026-01-01' , '2027-01-01' , 'Active');
        
INSERT INTO Claims(claim_id , policy_id , claim_date , claim_amount , status )
VALUES ('CLM901' , 'POL102' , '2024-06-15' , 12000000 , 'Approved'),
		('CLM902' , 'POL103' , '2025-10-20' , 50000000 , 'Pending'),
        ('CLM903' , 'POL101' , '2024-11-05' , 5500000 , 'Approved'),
        ('CLM904' , 'POL105' , '2026-01-15' , 2000000 , 'Rejected'),
        ('CLM905' , 'POL102' , '2025-02-10' , 120000000 , 'Approved');
        
INSERT INTO Claim_Processing_Log (log_id , claim_id , action_detail , recorded_at , processor)
VALUES ('L001' , 'CLM901' , 'Đã nhận hồ sơ hiện trường' , '2024-06-15 09:00' , 'Admin_01'),
		('L002' , 'CLM901' , 'Chấp nhận bồi thường xe tai nạn' , '2024-06-20 14:30' , 'Admin_01'),
        ('L003' , 'CLM902' , 'Đang thẩm định hồ sơ bệnh án' , '2025-10-21 10:00' , 'Admin_02'),
        ('L004' , 'CLM904' , 'Từ chối do lỗi cố ý của khách hàng' , '2026-01-16 16:00' , 'Admin_03'),
        ('L005' , 'CLM905' , 'Đã thanh toán qua chuyển khoản' , '2025-02-15 08:30' , 'Accountant_01');
        
-- CÂU 1

UPDATE Insurance_Packages
SET base_premium = base_premium * 0.15
WHERE max_limit > 500000000;

-- CAU 2
DELETE FROM  Claim_Processing_Log WHERE recorded_at < '2025-06-20';
-- CÂU 3
SELECT * FROM Policies 
WHERE status = 'Active' AND (start_date >='2026-01-01' AND end_date <= '2026-12-30');

-- câu 2:  lấy thông tin khách hàng


SELECT full_name , email FROM Customers
WHERE full_name LIKE '%Hoang%' AND join_date >= '2025-01-01';

-- CÂU 3 : SẮP XÉP claim_amount giam dan , 
-- bo qua ban gi dau tien lay 3 ban ghi tiêp theo

SELECT * FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;

-- CAU 1: SU DUNG LEFT JOIN  
-- p(ten khach hang ) , ip(package_name) , Policies(start_date) 
-- Claims ( claim_amount)

SELECT cu.full_name , ip.package_name , p.start_date , c.claim_amount
FROM Policies p 
LEFT JOIN Customers cu ON p.customer_id = cu.customer_id
LEFT JOIN Insurance_Packages ip ON p.package_id = ip.package_id
LEFT JOIN Claims c ON p.policy_id = c.policy_id;

-- thong ke tong so tien boi thuong da chi chả
SELECT p.policy_id , p.customer_id,
		SUM(c.claim_amount) AS TONGTIEN
FROM Claims c 
INNER JOIN Policies p ON c.policy_id = p.policy_id
WHERE c.status = 'Approved'
GROUP BY c.claim_id
HAVING SUM(c.claim_amount) > 50000000;
-- tim goi bao hiem co so luong khach hang dang ki nhieu nhat

-- tạo index 
CREATE INDEX idx_policy_status_date ON Policies ( status , start_date);

-- tạo view : Tên khach hang , so luong hop dong dang so huu , tong phí bao hiem
CREATE OR REPLACE VIEW vw_customer_summary AS
SELECT cu.full_name , 
		COUNT(ip.package_id) AS SOLuongHopDong,
        SUM(ip.base_premium)
FROM Policies p INNER JOIN Customers cu ON p.customer_id = cu.customer_id
INNER JOIN Insurance_Packages ip ON p.package_id = ip.package_id;

SELECT * FROM vw_customer_summary;


