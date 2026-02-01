create table accounts (
	account_id serial primary key,
	customer_name varchar(100),
	balance numeric(12,2),
	status varchar(10) default 'active'
);
create table transactions(
	trans_id serial primary key,
	account_id int references accounts (account_id),
	amount numeric(12,2),
	trans_type varchar(20),
	created_at timestamp default now()
);