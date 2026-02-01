create table accounts (
	account_id serial primary key,
	customer_name varchar(100),
	balance numeric(12,2)
);
create table transactions(
	trans_id serial primary key,
	account_id int references accounts (account_id),
	amount numeric(12,2),
	trans_type varchar(20),
	created_at timestamp default now()
);

insert into accounts (customer_name, balance) values 
	('trang iu',1000);

create or replace procedure log_giao_dich(
	p_account_id int,
	p_amount numeric
)
language plpgsql
as $$
declare
	v_balance numeric;
begin 
	select balance into v_balance from accounts where account_id = p_account_id;
	if v_balance < p_amount then
		raise exception 'khong du so du';
	else 
		update accounts set balance = balance - p_amount where account_id = p_account_id;
		insert into transactions (account_id,amount,trans_type, created_at) values
		(p_account_id,p_amount,'WITHDRAW',NOW());
	end if;
	exception 
		when others then
			raise exception 'co loi chuyen khoan';
end;
$$;
select * from accounts;
call log_giao_dich(1, 1000.00);
--khi so du khong du
call log_giao_dich(1, 2000.00);
