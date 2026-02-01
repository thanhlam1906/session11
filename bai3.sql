create table products (
	product_id serial primary key,
	product_name varchar(100),
	stock int,
	price numeric(10,2)
);

create table orders(
	order_id serial primary key,
	customer_name varchar(100),
	total_amount numeric(10,2),
	created_at timestamp default now()
);

create table orders_items(
	order_item_id serial primary key,
	order_id int references orders(order_id),
	product_id int references products(product_id),
	quantity int,
	subtotal numeric(10,2)
);
create or replace procedure buy_product (
	p_customer_name varchar,
	p_product1 int,
	p_qty1 int,
	p_product2 int,
	p_qty2 int
)
language plpgsql 
as $$
declare 
	v_stock int;
	v_order_id int;
	v_price numeric;
	
begin
-- tạo đơn hàng mới
	insert into orders (customer_name)
	values (p_customer_name) returning order_id into v_order_id;
-- kiểm tra và thêm sản phẩm 1
	select stock, price into v_stock, v_price 
	from products where product_id = p_product1;

	if v_stock < p_qty1 then
		raise exception 'không đủ tồn kho';
	else 
		update products set stock = stock - p_ty1 where product_id = p_product1;
		insert into order_items (order_id, product_id, quantity, subtotal) 
		values (v_order_id, p_product1, p_qty1, v_price );
	end if;


-- kiểm tra và thêm sản phẩm 2
	select stock, price into v_stock ,v_price 
	from products where product_id= p_product2;

	if v_stock < p_qty2 then
		raise exception 'khong đủ tồn kho';
	else 
		update products set stock = stock - p_ty2 where product_id = p_product2;
		insert into order_items (order_id, product_id, quantity, subtotal) 
		values (v_order_id, p_product1, p_qty2, v_price);
	end if;
	update orders
	set total_amount = (
		select sum(quantity * price) from order_items where order_id = v_order_id
	)
	where order_id = v_order_id;
end;
$$;

CALL place_order('Nguyen Van A', 1, 2, 2, 1);
