drop database if exists INSURANCE;
create database INSURANCE;
use INSURANCE;

create table if not exists person (
driver_id varchar(255) not null,
driver_name text not null,
address text not null,
primary key(driver_id)
);

create table if not exists car (
reg_no varchar(255) not null,
model text not null,
c_year int,
primary key (reg_no)
);
 
create table if not exists accident (
report_no int not null,
accident_date date,
location text,
primary key(report_no)
);

create table if not exists owns (
driver_id varchar(255) not null,
reg_no varchar(255) not null,
foreign key (driver_id) references person(driver_id) on delete cascade,
foreign key (reg_no) references car(reg_no) on delete cascade
);

create table if not exists participated (
driver_id varchar(255) not null,
reg_no varchar(255) not null,
report_no int not null,
damage_amt float not null,
foreign key (driver_id) references person(driver_id) on delete cascade,
foreign key (reg_no) references car(reg_no) on delete cascade,
foreign key (report_no) references accident(report_no) on delete cascade
);


show tables;
desc person;
desc owns;
desc accident;
desc car;
desc participated;

insert into person values
("D111", "driver_1", "mys"),
("D222", "Smith", "blore"),
("D333", "driver_3", "delhi"),
("D444", "driver_4", "hyd"),
("D555", "driver_5", "chennai");

insert into car values
("KA-20-AB-1122", "Swift", 2017),
("KA-22-AC-1234", "Mazda", 2020),
("KA-21-CD-3456", "Triber", 2021),
("KA-20-AD-2234", "Seltos", 2023),
("KA-22-GH-4567", "Tiago", 2019);

insert into accident values
(12345, "2024-12-12", "mys"),
(23456, "2024-03-03", "blore"),
(34567, "2021-04-05", "hyd"),
(45678, "2023-05-06", "mumbai"),
(56789, "2021-04-05", "delhi");

insert into owns values
("D111","KA-20-AB-1122"),
("D222", "KA-22-AC-1234"),
("D333", "KA-21-CD-3456"),
("D444", "KA-20-AD-2234"),
("D222", "KA-22-GH-4567");

insert into participated values
("D111","KA-20-AB-1122", 12345, 20000),
("D222", "KA-22-AC-1234", 23456, 15000),
("D333", "KA-21-CD-3456", 34567, 12000),
("D444", "KA-20-AD-2234", 45678, 10000),
("D222", "KA-22-GH-4567", 56789, 5000);

select * from person;
select * from car;
select * from owns;
select * from accident;
select * from participated;

-- total no of ppl who owned car that were invloved in an accident in 2021

select count(driver_id)
from participated p, accident a
where a.report_no= p.report_no
and a.accident_date like "2021%";

-- no of accident in which cars belonging to smith were invloved

select count(distinct a.report_no)
from accident a
where exists
(select * from person p, participated ptd
   where p.driver_id= ptd.driver_id
   and a.report_no= ptd.report_no
   and p.driver_name= "Smith");

select * from accident;
select * from participated;

-- add new accident --> both acc and participated table!!

insert into accident values
(45456, "2018-03-04", "hsn");

select * from accident;

insert into participated values
("D222", "KA-22-AC-1234", 45456, 30000);

-- delete mazda belonging to smith

delete from owns
where driver_id in
(select driver_id
from person 
where driver_name= "Smith")
and
reg_no in
(select reg_no
from car
where model= "Mazda"
);

select * from owns;

-- update damage amount for KA-09-MA-1234---> add at first onlyyyyy

update participated
set damage_amt= 17000
where reg_no= "KA-22-GH-4567"
and report_no= 56789;

select * from participated;

-- view which shows models and years of cars invloved in an accident

create view cars_in_accidents as
select distinct c.model, c.c_year
from car c
join participated p
on c.reg_no= p.reg_no;

select * from cars_in_accidents;

-- trigger that prevents driver from participating in more than 3 accidents in a given year

delimiter //

create trigger insuTrigger
before insert on participated
for each row
begin
  if (select count(*) from participated where driver_id= new.driver_id) >3 then
    signal sqlstate '45000'
    set message_text= "cant participate in more than 3 accidents";
  end if;
end;//

delimiter ;

insert into accident values
(11111, "2018-01-01", "mys");

select * from accident;

insert into participated values
("D222", "KA-22-AC-1234", 11111, 30000);

insert into accident values
(22222, "2018-06-06", "blore");

select * from accident;

insert into participated values
("D222", "KA-22-AC-1234", 222222, 30000);