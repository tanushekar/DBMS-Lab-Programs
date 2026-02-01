drop database if exists enrollment;

create database enrollment;
use enrollment;

create table student (
  regno varchar(13) primary key,
  name varchar(25) not null,
  major varchar(25) not null,
  bdate date not null
);

create table course (
  c_id int primary key,
  cname varchar(30) not null,
  dept varchar(100) not null
);

create table enroll (
  regno varchar(13) not null,
  c_id int not null,
  sem int not null,
  marks int not null,
  foreign key (regno) references student(regno) on delete cascade,
  foreign key (c_id) references course(c_id) on delete cascade
);

create table textbook (
  bookIsbn int primary key,
  book_title varchar(40) not null,
  publisher varchar(25) not null,
  author varchar(25) not null
);

create table bookAdoption (
  c_id int not null,
  sem int not null,
  bookIsbn int not null,
  foreign key (c_id) references course(c_id) on delete cascade,
  foreign key (bookIsbn) references textbook(bookIsbn) on delete cascade
);

insert into student values 
("01AB01", "Student_1", "DBMS", "2005-04-04"),
("01AB02", "Student_2", "Literature", "2004-10-10"),
("02CD01", "Student_3", "Philosophy", "2006-05-05"),
("02CD02", "Student_4", "History", "2005-02-02"),
("03CD01", "Student_5", "Computer Economics", "2006-08-08");

insert into course values
(001, "DBMS", "CS"),
(002, "Literature", "English"),
(003, "Philosophy", "Philosophy"),
(004, "History", "Social Science"),
(005, "Computer Economics", "CS");

insert into enroll values
("01AB01", 001, 5, 85),
("01AB02", 002, 6, 87),
("02CD01", 003, 3, 91),
("02CD02", 004, 3, 80),
("03CD01", 005, 5, 72);

insert into textbook values
(12345, "Operating Systems", "Pearson", "Silberschtaz"),
(23456, "Works of Shakespeare", "Oxford", "Shakespeare"),
(34567, "Immanuel Kant", "Penguin", "Immanuel Kant"),
(45678, "History of the world", "The times", "Richard Overy"),
(56789, "Behavioral Economics", "Pearson", "David orrel");

insert into bookAdoption values
(001, 5, 12345),
(002, 6, 23456),
(003, 3, 34567),
(004, 3, 45678),
(001, 6, 56789);                  -- adopted by cs dept

select * from student;
select * from course;
select * from enroll;
select * from textbook;
select * from bookAdoption;

-- add a new tb to the db and make this book adopted to some dept

insert into textbook values
(10101, "Wings of Fire", "Pearson", "Abdul Kalam");

insert into bookAdoption values
(001, 5, 10101);


-- produce list of tb--> course_id, isbn, booktitle, in alphabetical order for courses offered by the CS dept that uses more than 2 books

select c.c_id, t.bookIsbn, t.book_title
from course c, textbook t, bookAdoption ba
where c.c_id= ba.c_id
and t.bookIsbn= ba.bookIsbn
and c.dept= 'CS'

and 2< (
  select count(bookIsbn)
  from bookAdoption b
  where c.c_id= b.c_id
)

order by t.book_title;

-- list any dept that has all its adopted books published by a specific publisher

select distinct c.dept
  from course c
  where c.dept in
  (select c.dept
  from course c, bookAdoption b, textbook t
  where c.c_id= b.c_id
  and t.bookIsbn= b.bookIsbn
  and t.publisher= 'Pearson')
  
  and c.dept not in
  
  (select c.dept
  from course c, bookAdoption b, textbook t
  where c.c_id= b.c_id
  and t.bookIsbn= b.bookIsbn
  and t.publisher!= 'Pearson');

-- list students who have scored max marks in DBMS course

select s.regno, s.name, e.marks
from course c
join enroll e on c.c_id= e.c_id
join student s on s.regno= e.regno
where c.cname= 'DBMS'
and e.marks in (
               select max(e2.marks)
               from enroll e2
               join course c2 on e2.c_id= c2.c_id
               where c2.cname= 'DBMS'
               );
               
-- create view to display all the courses opted by a student along with marks obtained

create view student_course_marks1 as
select e.regno, c.cname, e.marks 
from course c, enroll e
where e.c_id= c.c_id 
and e.regno= '02CD01';

select * from student_course_marks1;

/*
create view student_course_marks2 as
select e.regno, c.cname, e.marks 
from course c, enroll e
where e.c_id= c.c_id 
and e.regno= '01AB02';

select * from student_course_marks2;
*/


-- trigger that prevents student from enrolling in a course if marks pre requisite is less than 40

delimiter //

create trigger lessmarks
before insert on enroll
for each row
begin 
  if(new.marks<40) then
    signal sqlstate '45000'
    set message_text="cant enroll..marks less than 40";
  end if;
end;//

delimiter ;

insert into enroll values 
("01AB01", 005, 5, 35);