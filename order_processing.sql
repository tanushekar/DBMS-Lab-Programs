drop database if exists order_processing;
create database order_processing;
use order_processing;

create table if not exists customers (
cust_id int primary key,
cname varchar(35) not null,
city varchar(35) not null
);

create table if not exists orders (
order_id int primary key,
odate date not null,
cust_id int,
order_amt int not null,
foreign key (cust_id) references customers(cust_id) on delete cascade
);

create table if not exists item (
item_id int primary key,
unitprice int not null
);

create table if not exists orderItems (
order_id int not null,
item_id int not null,
qty int not null,
foreign key (order_id) references orders(order_id) on delete cascade,
foreign key (item_id) references item(item_id) on delete cascade
);

create table warehouses (
warehouse_id int primary key,
city varchar(35) not null
);

create table if not exists shipments (
order_id int not null,
warehouse_id int not null,
ship_date date not null,
foreign key (order_id) references orders(order_id) on delete cascade,
foreign key (warehouse_id) references warehouses(warehouse_id) on delete cascade
);

insert into customers values
(0001, "cust_1", "mys"),
(0002, "cust_2", "blore"),
(0003, "Kumar", "mumbai"),
(0004, "cust_4", "delhi"),
(0005, "cust_5", "blore");

insert into orders values 
(001, "2025-01-01", 0001, 2000),
(002, "2024-05-05", 0002, 500),
(003, "2023-04-04", 0003, 2500),
(004, "2024-09-09", 0005, 1000),
(005, "2025-02-02", 0004, 1200);

insert into item values
(0001, 400),
(0002, 200),
(0003, 1000),
(0004, 100),
(0005, 500);

insert into warehouses values
(0001, "mys"),
(0002, "blore"),
(0003, "mumbai"),
(0004, "delhi"),
(0005, "chennai");

insert into orderItems values
(001, 0002, 5),
(002, 0005, 1),
(003, 0005, 5),
(004, 0003, 2),
(005, 0001, 4);

insert into shipments values
(001, 0002, "2025-02-02"),
(002, 0001, "2023-05-05"),
(003, 0003, "2023-05-05"),
(004, 0004, "2024-10-10"),
(005, 0003, "2025-03-03");

select * from customers;

select * from orders;

select * from item;

select * from orderItems;

select * from warehouses;

select * from shipments;

-- list all the ordersd and ship date for all orders shipped from warehouse 2
select order_id, ship_date 
from shipments 
where warehouse_id= 0002;

-- list warehouse info from where order for 'Kumar' was supplied, List the order# and warehouse#

select o.order_id, s.warehouse_id
from customers c
join orders o on c.cust_id= o.cust_id
join shipments s on o.order_id= s.order_id
where c.cname= 'Kumar';


-- produce listing: cname, no of orders, avg_order_amt

select c.cname, count(o.order_id) as no_of_orders, avg(o.order_amt) as avg_order_amt
from customers c
join orders o on c.cust_id= o.cust_id

group by c.cname;

-- delete all orders for customer 'Kumar'

delete from orders
where cust_id= (
  select cust_id
  from customers
  where cname= 'Kumar'
);

-- find the item with the maximum unit price

select * from item
where unitprice= (
  select max(unitprice)
  from item
);

-- a trigger that updates order_amt based on quantity and unitprice of order_item

delimiter //

create trigger updateOrderAmt
after insert on orderItems
for each row
begin
  update orders
  set order_amt= 
    new.qty * (
      select unitprice
      from item
      where item_id= new.item_id
	)
  where order_id= new.order_id;
end //

delimiter ;

insert into orders values
(006, "2021-12-03", 0004, 1200);

select * from Orders;
select * from orderItems;

insert into orderItems values
(006, 0001, 5);      

-- auto updates orders table also (to 2000)

-- create view to display order_id and shipment date of all orders shipped from warehouse 5

create view orders_warehouse_5 as
select s.order_id, s.ship_date
from shipments s
where s.warehouse_id= 5;

select * from orders_warehouse_5;


insert into orders values
(007, "2025-03-03", 0001, 2500);

insert into orderItems values
(007, 0002, 3);

insert into shipments values
(007, 0005, "2025-04-04");

insert into orders values
(008, "2025-04-04", 0002, 3500);

insert into orderItems values
(008, 0002, 3);

insert into shipments values
(008, 0005, "2025-04-04");

select * from orders;
select * from orderItems;

insert into orderItems values
(008, 0002, 10);