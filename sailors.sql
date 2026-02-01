drop database if exists sailorsDB;

create database sailorsDB;
use sailorsDB;

create table if not exists Sailors (
sid int,
sname varchar(25),
rating int not null,
age int not null,
primary key(sid)
);

create table if not exists Boat (
bid int primary key,
bname varchar(35) not null,
color varchar(25) not null
);

create table if not exists Reserves (
sid int not null, 
bid int not null,
sdate date not null,
foreign key (sid) references Sailors(sid) on delete cascade,
foreign key (bid) references Boat(bid) on delete cascade
);

insert into Sailors values
(1, "Albert", 5, 45),
(2, "Bob", 7, 49),
(3, "Danny", 9, 25),
(4, "Astorm Reed",7, 56),
(5, "Astormin",6, 34);

insert into Boat values
(1, "Boat_1", "Green"),
(2, "Boat_2", "Red"),
(103, "Boat_3", "Blue");

insert into Reserves values
(1, 103, "2025-01-01"),
(1, 2, "2022-10-10"),
(2, 1, "2023-02-02"),
(3, 2, "2023-03-03"),
(1, 1, "2025-04-03"),
(5, 103, "2025-05-06");

select * from Sailors;
select * from Boat;
select * from Reserves;

-- colors of boats reserved by Albert
select b.bid, color
from Sailors s, Boat b, Reserves r
where b.bid= r.bid and s.sid= r.sid 
and sname="Albert";

-- find all sailors with rating atleast 8 or reserved boat 103
(select sid from Sailors where rating>=8)
union
(select sid from Reserves where bid=103);

/*update Sailors
set rating=7
where sid=4;
*/
select * from Sailors;

-- sailors with "storm" in their name and not reserved a boat+  order in ASC

select distinct s.sname
from Sailors s
left join Reserves r 
on s.sid= r.sid
where r.sid is null and s.sname like "%storm%"

order by s.sname ASC;

-- names of sailors who have reserved all boats
select sname from Sailors s where not exists
  (select * from Boat b where not exists
    (select * from Reserves r where r.sid= s.sid and b.bid= r.bid));

-- name and age of the oldest sailor

select sname, age
from Sailors where age in (select max(age) from Sailors);


-- for each boat which was reserved by atleast 2 sailors over the age of 40, display bid and avg age 

select b.bid, avg(s.age) as average_age
from Sailors s, Boat b, Reserves r
where r.sid= s.sid and r.bid= b.bid and s.age>=40

group by bid
having count(distinct r.sid)>=2;


-- view that shpws names+ colors of all boats that have been reserved by a sailor with a specific rating

create view BoatsWithRatedSailor as
select distinct bname, color
from Sailors s, Boat b, Reserves r
where s.sid= r.sid and b.bid= r.bid
and s.rating=7;

select * from BoatsWithRatedSailor;

-- trigger that prevents boats from being deleted if they have active reservations

DELIMITER //
create trigger CheckAndDelete
before delete on Boat
for each row
BEGIN
  IF EXISTS (select * from Reserves where Reserves.bid= old.bid) THEN
    SIGNAL SQLSTATE '45000' SET message_text= 'Boat is reserved and cannot be deleted';
  END IF;
END;//

DELIMITER ;
    
delete from Boat 
where bid=103;

