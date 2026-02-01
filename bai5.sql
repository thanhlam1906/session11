-- Bảng khách hàng
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    balance NUMERIC(12,2)
);
-- Bảng sản phẩm
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    stock INT,
    price NUMERIC(10,2)
);

-- Bảng đơn hàng
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    total_amount NUMERIC(12,2),
    created_at TIMESTAMP DEFAULT NOW(),
    status VARCHAR(20) DEFAULT 'PENDING'
);

-- Bảng chi tiết đơn hàng
CREATE TABLE order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    subtotal NUMERIC(10,2)
);


create or replace procedure manage_stock(
	p_customer_id int,
	p_product_id_1 int, 
	p_qty_1 int,
	p_product_id_2 int,
	p_qty_2 int
)
language plpgsql
as $$
declare 
	v_price1 numeric; 
	v_price2 numeric;
	v_stock1 int;
	v_stock2 int;
	v_order_id int;
	v_balance numeric;
	
begin 
	select price into v_price1 from products where product_id = p_product_id_1;
	select price into v_price2 from products where product_id = p_product_id_2;
	select stock into v_stock1 from products where product_id = p_product_id_1;
	select stock into v_stock2 from products where product_id = p_product_id_2;
	select balance into v_balance from customers where customer_id = p_customer_id;
	insert into orders (name)
	values (p_customer_name) 
	returning order_id into v_order_id;
	
	if(v_price1 * q_ty1 + v_price2 * q_ty2 > v_balance) then
		raise exception 'vuot qua so du';
	else 
		if (q_ty1 > v_stock1) then
			raise exception 'ton kho da het';
		else 
			update products set stock = stock - q_ty1 where product_id = p_product_id_1;
			
			insert into order_items (order_id, product_id, quantity, subtotal) 
			values (v_order_id, p_product1, p_qty1, v_price1);
		end if;

			if (q_ty2> v_stock2) then
			raise exception 'ton kho da het';
		else 
			update products set stock = stock - q_ty2 where product_id = p_product_id_2;
			
			insert into order_items (order_id, product_id, quantity, subtotal) 
			values (v_order_id, p_product2, p_qty2, v_price2);
		end if;
	end if;
	update orders
	set subtotal = (
		select sum(quantity * price) from order_items where order_id = v_order_id
	), status = 'COMPLETED'
	where order_id = v_order_id;

	update customers 
	set balance = balance - ( 
		select total_amount from orders where order_id = v_order_id
	)
	where customer_id = p_customer_id;
end;
$$;



