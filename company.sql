drop database if exists company;

create database company;
use company;

create table Employee (
  ssn int primary key,
  name varchar(35) not null,
  address varchar(255) not null,
  sex varchar(7) not null,
  salary int not null,
  super_ssn int,
  d_no int,
  foreign key (super_ssn) references Employee(ssn) on delete set null
);

create table Department (
  d_no int primary key,
  dname varchar(100) not null,
  mgr_ssn int,
  mgr_start_date date,
  foreign key (mgr_ssn) references Employee(ssn) on delete cascade
);

create table DLocation (
  d_no int not null,
  d_loc varchar(100) not null,
  foreign key (d_no) references Department(d_no) on delete cascade
);

create table Project (
  p_no int primary key,
  p_name varchar(30) not null,
  p_loc varchar(30) not null,
  d_no int not null,
  foreign key (d_no) references Department(d_no) on delete cascade
);

create table WorksOn (
  ssn int not null,
  p_no int not null,
  hours int not null default 0,
  foreign key (ssn) references Employee(ssn) on delete cascade,
  foreign key (p_no) references Project(p_no) on delete cascade
);

insert into Employee values
(1, "Travis Scott", "Mys", "M", 1500000, 1, 205),
(2, "Emp_2", "Blore","F", 1700000, 1, 203),
(3, "Emp_3", "Chennai","M", 1000000, 1, 204),
(4, "Emp_4", "Delhi", "M", 1200000, 2, 205),
(5, "Emp_5", "Mumbai", "F", 2000000, 2, 202);

insert into Department values
(201, "Human Resources", 2, "2020-01-04"),
(202, "Quality Assessment", 1, "2022-02-03"),
(203, "System Assessment", 5, "2021-01-13"),
(204, "Production", 3, "2020-10-12"),
(205, "Accounts", 4, "2023-03-05");

insert into DLocation values
(201, "Blore"),
(202, "Mumbai"),
(203, "Chennai"),
(204, "Delhi"),
(205, "Pune");

insert into Project values
(1234, "Pro_1", "Mumbai", 204),
(2345, "IOT", "Blore", 205),
(3456, "Pro_3", "Mys", 203),
(4567, "Pro_4", "Delhi", 205),
(5678, "Pro_5", "Pune", 201);

insert into WorksOn values
(1, 2345, 4),     
(2, 1234, 5),
(3, 5678, 6),
(4, 3456, 5),
(5, 2345, 4);

select * from Employee;
select * from Department;
select * from DLocation;
select * from Project;
select * from WorksOn;

-- list of all p_no for projects that involve an emp whose last name is SCOTT
-- either as a worker or a mgr of the department that controls the project

select w.p_no, e.name
from Employee e
join WorksOn w on e.ssn= w.ssn
where e.name like "%Scott";

/*union

select p.p_no
from Employee e
join Department d on e.ssn= d.mgr_ssn
join Project p on d.d_no= p.d_no
where e.name like "%Scott';
*/

-- resulting salaries if every emp working on IOT project gets a 10% raise

select w.ssn, name, salary as old_salary, salary*1.1 as new_salary
from WorksOn w
join Employee e on e.ssn= w.ssn
and w.p_no= (select p_no from Project where p_name= 'IOT');

-- sum of salaries of all emp of 'Accounts' dept along with max, min and avg salary in this dept

select sum(salary) as sal_sum, max(salary) as sal_max, min(salary) as sal_min, avg(salary) as sal_avg 
from Employee e
join Department d on e.d_no= d.d_no
where d.dname= "Accounts";

insert into Employee values
(6, "Emp_6", "Mumbai", "F", 2500000, 3, 205);

-- name of employee who works on all projects controlled by dept 5(use NOT EXISTS operator)

-- not exists --> true if 0 rows in sub-query

select e.ssn, e.name, e.d_no
from Employee e
where NOT EXISTS (             
    select p.p_no
    from Project p                           
    where p.d_no=205                         -- p_no from dept 205 that e works on 
    and p.p_no not in (
                select p_no                   -- p_no that e works on
                from WorksOn w
                where w.ssn= e.ssn
                )
	);
    
insert into WorksOn values
(1, 4567, 5);

-- for each dept that has more than 5 emp, retrieve the dept_no and number of empl who make more than 6 lac

select d.d_no, count(*) from Department d
join Employee e on e.d_no= d.d_no 
where salary > 600000
group by d.d_no
having count(*)>5;

select * from Employee;

/*select * from Employee e
join Department d on e.d_no= d.d_no; */

insert into Employee values
(7, "Emp_7", "Mys", "M", 1000000, 3, 205),
(8, "Emp_8", "Pune", "F", 1400000, 3, 205),
(9, "Emp_9", "Blore", "M", 800000, 4, 205);

-- view that shows name, dept name and location of all employees

create view emp_details as
select name, dname, d_loc 
from Employee e
join Department d
on e.d_no= d.d_no
join DLocation d1 on d.d_no= d1.d_no;

select * from emp_details;

-- trigger that prevents a project from being deleted if it is currently being worked by any emp

DELiMITER //

create trigger PreventDelete
before delete on Project
for each row
begin
  if exists (select * from WorksOn where p_no= old.p_no) then
    signal sqlstate '45000' 
    set message_text='this project is currently assigned to an emp';
  end if;
end;//

DELIMITER ;

delete from Project where p_no=1234;
