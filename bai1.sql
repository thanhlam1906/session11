create table flight (
	flight_id serial primary key,
	flight_name varchar(100),
	available_seats int
);
create table booking (
	booking_id serial primary key,
	flight_id int references flights(flight_id),
	customer_name varchar(100)
);
insert into flights (flight_name, available_seats)
values ('VN123',3), ('VN456',2);

--Tạo Transaction đặt vé thành công
	--Bắt đầu transaction bằng BEGIN;
	--Giảm số ghế của chuyến bay 'VN123' đi 1
	--Thêm bản ghi đặt vé của khách hàng 'Nguyen Van A'
	--Kết thúc bằng COMMIT;
	--Kiểm tra lại dữ liệu bảng flights và bookings

	create or replace procedure order_ticket_flight(
		p_flight_id int,
		p_customer_name varchar(100)
	)
	language plpgsql
	as $$
	begin 
		update flight set available_seat = available_seat - 1 where flight_id = p_flight_id;
		insert into booking (flight_id, customer_name) values (p_flight_id,p_customer_name);

		exception 
			when others then
				rollback;
				raise exception 'co loi xay ra khong the dat ve';
	end;
	$$
				
	call order_ticket_flight(1, 'Nguyen Van Cuong');
--Mô phỏng lỗi và Rollback
	--Thực hiện lại các bước trên nhưng nhập sai flight_id trong bảng bookings
	--Gọi ROLLBACK; để hủy toàn bộ thay đổi
	--Kiểm tra lại dữ liệu và chứng minh rằng số ghế không thay đổi--
