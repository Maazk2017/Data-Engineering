use role sysadmin;

// Create a new database and set the context to use the new database
CREATE DATABASE library_card_catalog comment = 'DWW Lesson 10';

//Set the worksheet context to use the new database
USE DATABASE library_card_catalog;

// Create the book table and use AUTOINCREMENT to generate a UID for each new row
CREATE OR REPLACE TABLE BOOK(
    book_uid NUMBER AUTOINCREMENT,
    TITLE VARCHAR(50),
    YEAR_PUBLISHED NUMBER(4, 0)
);

insert into book(title, year_published)
values
 ('Food',2001)
,('Food',2006)
,('Food',2008)
,('Food',2016)
,('Food',2015);

SELECT * FROM BOOK;

// Create Author table
CREATE OR REPLACE TABLE AUTHOR(
    author_uid NUMBER AUTOINCREMENT,
    first_name VARCHAR(50),
    middle_name VARCHAR(50),
    last_name VARCHAR(50)
);

ALTER TABLE AUTHOR ALTER COLUMN author_uid NUMBER

// Insert the first two authors into the Author table
insert into author(author_uid, first_name, middle_name, last_name)  
values
(1, 'Fiona', '','Macdonald')
,(2, 'Gian','Paulo','Faleschini');

SELECT * FROM AUTHOR;

// Create a Sequence


SELECT seq_author_uid.nextval;
SHOW SEQUENCES;
SELECT SEQ_AUTHOR_UID.nextval, SEQ_AUTHOR_UID.nextval;

CREATE OR REPLACE SEQUENCE library_card_catalog.public.seq_author_uid
start = 3
increment = 1
ORDER
comment = 'Use this to fill in the AUTHOR_UID every time you add a row';

insert into author(author_uid,first_name, middle_name, last_name) 
values
(seq_author_uid.nextval, 'Laura', 'K','Egendorf')
,(seq_author_uid.nextval, 'Jan', '','Grover')
,(seq_author_uid.nextval, 'Jennifer', '','Clapp')
,(seq_author_uid.nextval, 'Kathleen', '','Petelinsek');

// Create the BOOK_TO_AUTHOR Bridge Table
CREATE TABLE BOOK_TO_AUTHOR
(
    book_uid NUMBER,
    author_uid NUMBER
);

insert into book_to_author(book_uid, author_uid)
values
 (1,1)  // This row links the 2001 book to Fiona Macdonald
,(1,2)  // This row links the 2001 book to Gian Paulo Faleschini
,(2,3)  // Links 2006 book to Laura K Egendorf
,(3,4)  // Links 2008 book to Jan Grover
,(4,5)  // Links 2016 book to Jennifer Clapp
,(5,6); // Links 2015 book to Kathleen Petelinsek


SELECT * FROM book_to_author ba
JOIN author a 
ON ba.author_uid = a.author_uid
JOIN book b
ON ba.book_uid = b.book_uid;

TRUNCATE TABLE LIBRARY_CARD_CATALOG.PUBLIC.BOOK_TO_AUTHOR;;


-- Set your worksheet drop lists
-- DO NOT EDIT THE CODE 
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (  
     SELECT 'DWW15' as step 
     ,( select count(*) 
      from LIBRARY_CARD_CATALOG.PUBLIC.Book_to_Author ba 
      join LIBRARY_CARD_CATALOG.PUBLIC.author a 
      on ba.author_uid = a.author_uid 
      join LIBRARY_CARD_CATALOG.PUBLIC.book b 
      on b.book_uid=ba.book_uid) as actual 
     , 6 as expected 
     , '3NF DB was Created.' as description  
); 