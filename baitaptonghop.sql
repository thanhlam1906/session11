-- Bảng tài khoản ngân hàng

CREATE TABLE tai_khoan (
    id VARCHAR(10) PRIMARY KEY,
    ten_tai_khoan VARCHAR(100) NOT NULL,
    so_du DECIMAL(15,2) NOT NULL DEFAULT 0,
    trang_thai VARCHAR(20) DEFAULT 'ACTIVE',
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng giao dịch

CREATE TABLE giao_dich (
    id SERIAL PRIMARY KEY,
    tai_khoan_nguoi_gui VARCHAR(10),
    tai_khoan_nguoi_nhan VARCHAR(10),
    so_tien DECIMAL(15,2),
    loai_giao_dich VARCHAR(50),
    thoi_gian TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    trang_thai VARCHAR(20),
    mo_ta TEXT
);

 

-- Bảng vé xem phim (cho phần Isolation Levels)

CREATE TABLE ve_phim (
    id SERIAL PRIMARY KEY,
    suat_chieu_id VARCHAR(10),
    ten_phim VARCHAR(100),
    so_luong_con INT NOT NULL,
    gia_ve DECIMAL(10,2),
    ngay_chieu DATE
);

-- Thêm dữ liệu tài khoản

INSERT INTO tai_khoan (id, ten_tai_khoan, so_du, trang_thai) VALUES 
('TK001', 'Nguyen Van A', 5000000, 'ACTIVE'),
('TK002', 'Tran Thi B', 3000000, 'ACTIVE'),
('TK003', 'Le Van C', 1000000, 'LOCKED'),
('TK004', 'Pham Thi D', 2000000, 'ACTIVE'),
('TK005', 'Bank Fee Account', 0, 'ACTIVE');

 

-- Thêm dữ liệu vé phim

INSERT INTO ve_phim (suat_chieu_id, ten_phim, so_luong_con, gia_ve, ngay_chieu) VALUES 
('SC001', 'Avengers: Endgame', 5, 80000, '2024-01-15'),
('SC002', 'Spider-Man: No Way Home', 3, 75000, '2024-01-16'),
('SC003', 'The Batman', 1, 85000, '2024-01-17');  -- Chỉ còn 1 vé!


select * from tai_khoan;
-- Code có vấn đề (KHÔNG an toàn):
UPDATE tai_khoan SET so_du = so_du - 1000000 WHERE id = 'TK001';

-- Giả sử dòng này bị lỗi syntax hoặc mất điện
UPDATE tai_khoan SET so_du = so_du + 1000000 WHERE id = 'TK022';  -- Lỗi cố ý
-- Kết quả: Câu lệnh update này không được hiện vì không tồn tại id, do đó số tiền
-- Không được cộng vào tài khoản chính xác.

/*
Yêu cầu: Viết lại nghiệp vụ chuyển khoản sử dụng 

BEGIN/COMMIT/ROLLBACK

-- Em hãy viết code chuyển khoản AN TOÀN tại đây:
*/
CREATE OR REPLACE PROCEDURE chuyen_tien(
    p_ma_tk_nguoi_gui VARCHAR(10),
    p_ma_tk_nguoi_nhan VARCHAR(10), 
    p_so_tien DECIMAL(15,2),
    p_noi_dung TEXT DEFAULT NULL
)
language plpgsql
as $$
declare
	tk_nguoi_gui_id VARCHAR(10);	
	tk_nguoi_nhan_id VARCHAR(10);	
begin
	select id into tk_nguoi_gui_id from Tai_Khoan where id = p_ma_tk_nguoi_gui;
	select id into tk_nguoi_nhan_id from Tai_Khoan where id = p_ma_tk_nguoi_nhan;
	if not exists (select * from Tai_Khoan where id = p_ma_tk_nguoi_gui and trang_thai = 'ACTIVE' ) then
		-- Kiểm tra tài khoản gửi có tồn tại hoặc hoạt động hay không?
		raise exception 'Tài khoản gửi: % không tồn tại hoặc không hoạt động!',p_ma_tk_nguoi_gui;
	else
		if not exists (select * from Tai_Khoan where id = p_ma_tk_nguoi_nhan and trang_thai = 'ACTIVE' ) then
			-- Kiểm tra tài khoản nhận có tồn tại hoặc hoạt động hay không?
			raise exception 'Tài khoản nhận: % không tồn tại hoặc không hoạt động!',p_ma_tk_nguoi_nhan;
		else
			if not exists (select * from Tai_Khoan where id = p_ma_tk_nguoi_gui and so_du>p_so_tien) then
				-- Kiểm tra số dư tài khoản gửi có đủ số tiền hay không?
				raise notice 'Tài khoản gửi: % không đủ số dư: %!',p_ma_tk_nguoi_gui,p_so_tien;
			else
				-- xử lý chuyển tiền
				update Tai_Khoan set so_du = so_du - p_so_tien where id = p_ma_tk_nguoi_gui;
				update Tai_Khoan set so_du = so_du + p_so_tien where id = p_ma_tk_nguoi_nhan;

				-- Ghi giao dịch
				insert into Giao_Dich(tai_khoan_nguoi_gui,tai_khoan_nguoi_nhan,so_tien,loai_giao_dich,trang_thai,mo_ta)
				values (tk_nguoi_gui_id,tk_nguoi_nhan_id,p_so_tien,'CHUYEN_TIEN','SUCCESS',p_noi_dung);
			end if;
		end if;
	end if;
	-- exception
	-- 	when others then
	-- 		rollback;
	-- 		raise exception 'Có lỗi xảy ra!';
end $$;

-- test
call chuyen_tien('TK001','TK002',10000000,'TK001 chuyển tiền cho TK002');
call chuyen_tien('TK011','TK002',10000000,'TK001 chuyển tiền cho TK002');
call chuyen_tien('TK001','TK022',10000000,'TK001 chuyển tiền cho TK002');
call chuyen_tien('TK001','TK002',1000000,'TK001 chuyển tiền cho TK002 1tr');

select * from tai_khoan;
select * from giao_dich;

--------------------------
-- READ COMMITTED, REPEATABLE READ, hay SERIALIZABLE?

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN;

-- Bước 1: Kiểm tra số lượng vé

SELECT so_luong_con FROM ve_phim WHERE suat_chieu_id = 'SC003';

-- Bước 2: Giả sử User A quyết định mua, nhưng chưa UPDATE ngay

-- (Đợi 10 giây để User B kịp chạy)

SELECT pg_sleep(30); 

-- Bước 3: Trừ vé

UPDATE ve_phim SET so_luong_con = so_luong_con - 1 

WHERE suat_chieu_id = 'SC003' AND so_luong_con > 0; 

COMMIT;



select * from ve_phim;

update ve_phim set so_luong_con = 1 where id = 3;