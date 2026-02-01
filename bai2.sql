create table accounts (
	account_id serial primary key,
	owner_name varchar(100),
	balance numeric(10,2) check (balance >= 0)
);

insert into accounts (owner_name, balance)
values ('A', 500.00), ('B',300.00);

create or replace procedure giao_dich(
	p_account_id_1 int,
	p_account_id_2 int,
	P_transaction_amount numeric 
)
language plpgsql 
as $$
begin 
	update accounts set balance = balance - p_transaction_amount  where account_id = p_account_id_1;
	update accounts set balance = balance + p_transaction_amount  where account_id = p_account_id_2;
	
	if not found then 
		raise exception 'khong id khong ton tai';
	end if;
	exception 
		when others then
			rollback; 
			raise exception 'loi giao dich khong the chuyen tien';
end;
$$
select * from accounts
call giao_dich(1,2,200);
	