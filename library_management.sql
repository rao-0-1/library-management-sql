-- Library Management System
-- a small library database in plain SQL: books, authors, members and loans.
-- just run the whole file from top to bottom. it deletes and recreates the
-- tables at the start, so you can run it again as many times as you want.


-- ========== PART 1: CREATE THE TABLES ==========

-- remove old tables if you run this file again.
-- loans goes first because it points to books and members
DROP VIEW IF EXISTS book_availability;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS authors;


CREATE TABLE authors (
    author_id  INT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    country    VARCHAR(50)
);


CREATE TABLE books (
    book_id         INT PRIMARY KEY,
    title           VARCHAR(200) NOT NULL,
    author_id       INT NOT NULL,
    genre           VARCHAR(50),
    published_year  INT,
    total_copies    INT NOT NULL DEFAULT 1,
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
);


CREATE TABLE members (
    member_id   INT PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    join_date   DATE NOT NULL
);


-- one row every time someone borrows a book.
-- return_date stays NULL until the book is brought back
CREATE TABLE loans (
    loan_id      INT PRIMARY KEY,
    book_id      INT NOT NULL,
    member_id    INT NOT NULL,
    loan_date    DATE NOT NULL,
    due_date     DATE NOT NULL,
    return_date  DATE,
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);


-- a view is basically a saved query you can use like a table.
-- this one shows how many copies of each book are on the shelf right now:
-- total copies minus the loans that are not returned yet.
-- (the return_date check is in the ON part and not in WHERE, otherwise
--  books that nobody has borrowed would disappear from the result)
CREATE VIEW book_availability AS
SELECT
    b.book_id,
    b.title,
    b.total_copies,
    b.total_copies - COUNT(l.loan_id) AS available_copies
FROM books b
LEFT JOIN loans l
    ON l.book_id = b.book_id
    AND l.return_date IS NULL
GROUP BY b.book_id, b.title, b.total_copies;



-- ========== PART 2: SAMPLE DATA ==========

INSERT INTO authors (author_id, name, country) VALUES
(1, 'George Orwell', 'United Kingdom'),
(2, 'Jane Austen', 'United Kingdom'),
(3, 'Harper Lee', 'United States'),
(4, 'J.R.R. Tolkien', 'United Kingdom'),
(5, 'Paulo Coelho', 'Brazil'),
(6, 'Chinua Achebe', 'Nigeria'),
(7, 'Haruki Murakami', 'Japan'),
(8, 'Agatha Christie', 'United Kingdom'),
(9, 'Fyodor Dostoevsky', 'Russia'),
(10, 'Robert C. Martin', 'United States');


INSERT INTO books (book_id, title, author_id, genre, published_year, total_copies) VALUES
(1, '1984', 1, 'Dystopian', 1949, 3),
(2, 'Animal Farm', 1, 'Classic', 1945, 2),
(3, 'Pride and Prejudice', 2, 'Romance', 1813, 2),
(4, 'To Kill a Mockingbird', 3, 'Classic', 1960, 2),
(5, 'The Hobbit', 4, 'Fantasy', 1937, 3),
(6, 'The Fellowship of the Ring', 4, 'Fantasy', 1954, 1),
(7, 'The Alchemist', 5, 'Fiction', 1988, 2),
(8, 'Things Fall Apart', 6, 'Classic', 1958, 1),
(9, 'Norwegian Wood', 7, 'Fiction', 1987, 1),
(10, 'Kafka on the Shore', 7, 'Fiction', 2002, 1),
(11, 'Murder on the Orient Express', 8, 'Mystery', 1934, 2),
(12, 'And Then There Were None', 8, 'Mystery', 1939, 1),
(13, 'Crime and Punishment', 9, 'Classic', 1866, 1),
(14, 'Clean Code', 10, 'Programming', 2008, 2);


INSERT INTO members (member_id, first_name, last_name, email, join_date) VALUES
(1, 'Ali', 'Hassan', 'ali.hassan@example.com', '2025-01-14'),
(2, 'Sara', 'Becker', 'sara.becker@example.com', '2025-03-02'),
(3, 'Lukas', 'Schmidt', 'lukas.schmidt@example.com', '2025-06-19'),
(4, 'Emma', 'Wilson', 'emma.wilson@example.com', '2025-09-07'),
(5, 'Omar', 'Farooq', 'omar.farooq@example.com', '2026-01-11'),
(6, 'Lena', 'Fischer', 'lena.fischer@example.com', '2026-02-23'),
(7, 'Daniel', 'Costa', 'daniel.costa@example.com', '2026-05-30'),
(8, 'Aisha', 'Khan', 'aisha.khan@example.com', '2026-10-12');


-- books are lent for 14 days.
-- the loans with NULL as return_date are still out
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date) VALUES
(1, 1, 1, '2026-09-02', '2026-09-16', '2026-09-14'),
(2, 5, 2, '2026-09-05', '2026-09-19', '2026-09-25'),
(3, 7, 3, '2026-09-10', '2026-09-24', '2026-09-20'),
(4, 1, 4, '2026-09-18', '2026-10-02', '2026-10-01'),
(5, 11, 5, '2026-09-22', '2026-10-06', '2026-10-10'),
(6, 8, 2, '2026-09-28', '2026-10-12', '2026-10-09'),
(7, 14, 1, '2026-10-01', '2026-10-15', '2026-10-12'),
(8, 5, 6, '2026-10-03', '2026-10-17', '2026-10-16'),
(9, 3, 2, '2026-10-08', '2026-10-22', '2026-10-21'),
(10, 9, 7, '2026-10-15', '2026-10-29', NULL),
(11, 1, 3, '2026-10-20', '2026-11-03', '2026-11-05'),
(12, 13, 4, '2026-11-02', '2026-11-16', NULL),
(13, 5, 1, '2026-11-10', '2026-11-24', NULL),
(14, 6, 5, '2026-11-18', '2026-12-02', NULL),
(15, 7, 6, '2026-11-20', '2026-12-04', NULL),
(16, 1, 2, '2026-11-24', '2026-12-08', NULL),
(17, 14, 3, '2026-11-25', '2026-12-09', NULL);



-- ========== PART 3: QUERIES ==========

-- 1. all books with their author
SELECT b.book_id, b.title, a.name AS author, b.genre, b.published_year
FROM books b
JOIN authors a ON a.author_id = b.author_id
ORDER BY b.title;


-- 2. search a book by title
-- LOWER() makes the search ignore upper and lower case
SELECT book_id, title
FROM books
WHERE LOWER(title) LIKE '%hobbit%';


-- 3. all books by one author
SELECT b.title, b.published_year
FROM books b
JOIN authors a ON a.author_id = b.author_id
WHERE a.name = 'George Orwell'
ORDER BY b.published_year;


-- 4. books that can be borrowed right now (at least one copy on the shelf)
SELECT title, available_copies
FROM book_availability
WHERE available_copies > 0
ORDER BY title;


-- 5. who has which book at the moment
SELECT m.first_name, m.last_name, b.title, l.loan_date, l.due_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b ON b.book_id = l.book_id
WHERE l.return_date IS NULL
ORDER BY l.due_date;


-- 6. overdue books: not returned yet and the due date has already passed
-- the result changes depending on the day you run it (because of CURRENT_DATE)
SELECT m.first_name, m.last_name, m.email, b.title, l.due_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b ON b.book_id = l.book_id
WHERE l.return_date IS NULL
  AND l.due_date < CURRENT_DATE
ORDER BY l.due_date;

-- if you also want the number of days late, add one of these to the SELECT.
-- every database does date maths a bit differently:
--   MySQL:      DATEDIFF(CURRENT_DATE, l.due_date) AS days_late
--   PostgreSQL: CURRENT_DATE - l.due_date AS days_late
--   SQLite:     julianday(CURRENT_DATE) - julianday(l.due_date) AS days_late


-- 7. books that were brought back late
SELECT m.first_name, m.last_name, b.title, l.due_date, l.return_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b ON b.book_id = l.book_id
WHERE l.return_date > l.due_date
ORDER BY l.return_date;


-- 8. borrowing history of one member (member 2 is Sara)
SELECT b.title, l.loan_date, l.return_date
FROM loans l
JOIN books b ON b.book_id = l.book_id
WHERE l.member_id = 2
ORDER BY l.loan_date;


-- 9. how many books and copies we have in each genre
SELECT genre, COUNT(*) AS titles, SUM(total_copies) AS copies
FROM books
GROUP BY genre
ORDER BY titles DESC, genre;


-- 10. top 5 most borrowed books
SELECT b.title, COUNT(l.loan_id) AS times_borrowed
FROM books b
JOIN loans l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC, b.title
LIMIT 5;


-- 11. every member and how many books they have borrowed in total
-- LEFT JOIN so members with 0 loans are shown too
SELECT m.first_name, m.last_name, COUNT(l.loan_id) AS total_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.first_name, m.last_name
ORDER BY total_loans DESC, m.first_name;


-- 12. members who never borrowed anything
SELECT m.first_name, m.last_name, m.join_date
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
WHERE l.loan_id IS NULL;


-- 13. books nobody has borrowed yet
SELECT b.title
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.title;


-- 14. authors with more than one book in the library
SELECT a.name, COUNT(b.book_id) AS book_count
FROM authors a
JOIN books b ON b.author_id = a.author_id
GROUP BY a.author_id, a.name
HAVING COUNT(b.book_id) > 1
ORDER BY a.name;


-- 15. quick overview of the whole library
SELECT
    (SELECT COUNT(*) FROM books) AS titles,
    (SELECT SUM(total_copies) FROM books) AS copies,
    (SELECT COUNT(*) FROM members) AS members,
    (SELECT COUNT(*) FROM loans WHERE return_date IS NULL) AS books_out_now;



-- ========== PART 4: BORROWING AND RETURNING ==========
-- the everyday stuff. everything from here on changes the data

-- a new member signs up
INSERT INTO members (member_id, first_name, last_name, email, join_date)
VALUES (9, 'Yusuf', 'Ahmed', 'yusuf.ahmed@example.com', '2026-11-29');


-- a new book arrives. the author isn't in the database yet,
-- so the author has to be added first (because of the foreign key)
INSERT INTO authors (author_id, name, country)
VALUES (11, 'Matt Haig', 'United Kingdom');

INSERT INTO books (book_id, title, author_id, genre, published_year, total_copies)
VALUES (15, 'The Midnight Library', 11, 'Fiction', 2020, 2);


-- the library buys one more copy of The Hobbit
UPDATE books
SET total_copies = total_copies + 1
WHERE book_id = 5;


-- before lending a book, check that a copy is free
SELECT title, available_copies
FROM book_availability
WHERE book_id = 15;


-- Yusuf borrows The Midnight Library for 2 weeks
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date)
VALUES (18, 15, 9, '2026-11-29', '2026-12-13', NULL);


-- Daniel brings back Norwegian Wood (loan 10)
UPDATE loans
SET return_date = '2026-11-29'
WHERE loan_id = 10;


-- Omar wants to keep The Fellowship of the Ring one more week (loan 14)
UPDATE loans
SET due_date = '2026-12-09'
WHERE loan_id = 14;


-- Ali changed his email address
UPDATE members
SET email = 'ali.h@example.com'
WHERE member_id = 1;


-- the only copy of And Then There Were None got damaged, so it's removed.
-- this works because nobody ever borrowed it. if a loan pointed to this book
-- the foreign key would block the delete, so we don't lose any loan history
DELETE FROM books
WHERE book_id = 12;


-- check what changed
SELECT * FROM book_availability ORDER BY book_id;
SELECT * FROM loans WHERE loan_id IN (10, 14, 18);
