-- CREATE TABLES

-- Remove old tables so the project can start fresh
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS authors;

-- Store information about authors
CREATE TABLE authors (
    author_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);

-- Store information about books
CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author_id INT NOT NULL,
    genre VARCHAR(50),
    published_year INT,
    total_copies INT NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
);

-- Store information about library members
CREATE TABLE members (
    member_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    join_date DATE NOT NULL
);

-- Keep track of books borrowed by members
-- The return date stays NULL until the book is returned
CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    CHECK (due_date >= loan_date),
    CHECK (return_date >= loan_date),
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

-- Check how many copies of each book are available
CREATE OR REPLACE VIEW book_availability AS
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

-- ADD SAMPLE DATA
-- Add authors
INSERT INTO authors (author_id, name, country) VALUES
(1, 'George Orwell', 'United Kingdom'),
(2, 'Jane Austen', 'United Kingdom'),
(3, 'Harper Lee', 'United States'),
(4, 'J.R.R. Tolkien', 'United Kingdom'),
(5, 'Haruki Murakami', 'Japan'),
(6, 'Agatha Christie', 'United Kingdom');

-- Add books to the library
INSERT INTO books (book_id, title, author_id, genre, published_year, total_copies) VALUES
(1, '1984', 1, 'Dystopian', 1949, 3),
(2, 'Animal Farm', 1, 'Classic', 1945, 2),
(3, 'Pride and Prejudice', 2, 'Romance', 1813, 2),
(4, 'To Kill a Mockingbird', 3, 'Classic', 1960, 2),
(5, 'The Hobbit', 4, 'Fantasy', 1937, 3),
(6, 'Norwegian Wood', 5, 'Fiction', 1987, 1),
(7, 'Murder on the Orient Express', 6, 'Mystery', 1934, 2);

-- Add library members
INSERT INTO members (member_id, first_name, last_name, email, join_date) VALUES
(1, 'Ali', 'Hassan', 'ali.hassan@example.com', '2025-01-14'),
(2, 'Sara', 'Arooj', 'sara.arooj@example.com', '2025-03-02'),
(3, 'Lukas', 'Schmidt', 'lukas.schmidt@example.com', '2025-06-19'),
(4, 'Emma', 'Wilson', 'emma.wilson@example.com', '2025-09-07'),
(5, 'Omar', 'Farooq', 'omar.farooq@example.com', '2026-01-11'),
(6, 'Daniel', 'Costa', 'daniel.costa@example.com', '2026-05-30'),
(7, 'Aisha', 'Khan', 'aisha.khan@example.com', '2026-10-12');

-- Add borrowing records
-- (NULL means the book has not been returned yet)
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date) VALUES
(1, 1, 1, '2026-09-02', '2026-09-16', '2026-09-14'),
(2, 5, 2, '2026-09-05', '2026-09-19', '2026-09-25'),
(3, 3, 3, '2026-10-08', '2026-10-22', '2026-10-21'),
(4, 7, 4, '2026-10-10', '2026-10-24', '2026-10-28'),
(5, 6, 6, '2026-10-15', '2026-10-29', NULL),
(6, 1, 2, '2026-11-18', '2026-12-02', NULL),
(7, 5, 5, '2026-11-18', '2026-12-02', NULL);

-- SQL QUERIES
-- 1. Show all books with their authors
SELECT b.book_id, b.title, a.name AS author, b.genre, b.published_year
FROM books b
JOIN authors a ON a.author_id = b.author_id
ORDER BY b.title;

-- 2. Search for a book by its title
SELECT book_id, title
FROM books
WHERE LOWER(title) LIKE '%hobbit%';

-- 3. Show all books written by 'George Orwell'
SELECT b.title, b.published_year
FROM books b
JOIN authors a ON a.author_id = b.author_id
WHERE a.name = 'George Orwell'
ORDER BY b.published_year;

-- 4. Show books that are available to borrow
SELECT title, available_copies
FROM book_availability
WHERE available_copies > 0
ORDER BY title;

-- 5. Show which members currently have books
SELECT m.first_name, m.last_name, b.title, l.loan_date, l.due_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b ON b.book_id = l.book_id
WHERE l.return_date IS NULL
ORDER BY l.due_date;

-- 6. Find books that are overdue and not returned
SELECT m.first_name, m.last_name, m.email, b.title, l.due_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b ON b.book_id = l.book_id
WHERE l.return_date IS NULL
AND l.due_date < CURRENT_DATE
ORDER BY l.due_date;

-- 7. Show books that were returned late
SELECT m.first_name, m.last_name, b.title, l.due_date, l.return_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b ON b.book_id = l.book_id
WHERE l.return_date > l.due_date
ORDER BY l.return_date;

-- 8. Show the borrowing history of 'Sara'
SELECT b.title, l.loan_date, l.return_date
FROM loans l
JOIN books b ON b.book_id = l.book_id
WHERE l.member_id = 2
ORDER BY l.loan_date;

-- 9. Count the books and copies in each genre
SELECT genre, COUNT(*) AS titles, SUM(total_copies) AS copies
FROM books
GROUP BY genre
ORDER BY titles DESC, genre;

-- 10. Show the five most borrowed books
SELECT b.title, COUNT(l.loan_id) AS times_borrowed
FROM books b
JOIN loans l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC, b.title
LIMIT 5;

-- 11. Show all members and how many times they borrowed a book
SELECT m.first_name, m.last_name, COUNT(l.loan_id) AS total_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.first_name, m.last_name
ORDER BY total_loans DESC, m.first_name;

-- 12. Find members who have never borrowed a book
SELECT m.first_name, m.last_name, m.join_date
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
WHERE l.loan_id IS NULL;

-- 13. Find books that have never been borrowed
SELECT b.title
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.title;

-- 14. Find authors who have more than one book
SELECT a.name, COUNT(b.book_id) AS book_count
FROM authors a
JOIN books b ON b.author_id = a.author_id
GROUP BY a.author_id, a.name
HAVING COUNT(b.book_id) > 1
ORDER BY a.name;

-- 15. Show a quick summary of the library
SELECT
    (SELECT COUNT(*) FROM books) AS titles,
    (SELECT SUM(total_copies) FROM books) AS copies,
    (SELECT COUNT(*) FROM members) AS members,
    (SELECT COUNT(*) FROM loans WHERE return_date IS NULL) AS books_out_now;

-- BORROWING AND RETURNING BOOKS

-- Add a new member to the library
INSERT INTO members (member_id, first_name, last_name, email, join_date)
VALUES (8, 'Yusuf', 'Ahmed', 'yusuf.ahmed@example.com', '2026-11-29');

-- Add a new author first
INSERT INTO authors (author_id, name, country)
VALUES (7, 'Matt Haig', 'United Kingdom');

-- Add a new book by that author
INSERT INTO books (book_id, title, author_id, genre, published_year, total_copies)
VALUES (8, 'The Midnight Library', 7, 'Fiction', 2020, 2);

-- Buy one more copy of The Hobbit
UPDATE books
SET total_copies = total_copies + 1
WHERE book_id = 5;

-- Check if The Midnight Library is available
SELECT title, available_copies
FROM book_availability
WHERE book_id = 8;

-- Yusuf borrows The Midnight Library for two weeks
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date)
VALUES (8, 8, 8, '2026-11-29', '2026-12-13', NULL);

-- Daniel returns Norwegian Wood
UPDATE loans
SET return_date = '2026-11-29'
WHERE loan_id = 5;

-- Give Omar one more week to return his book
UPDATE loans
SET due_date = '2026-12-09'
WHERE loan_id = 7;

-- Update Ali's email address
UPDATE members
SET email = 'ali.h@example.com'
WHERE member_id = 1;

-- Remove a book that nobody has borrowed
DELETE FROM books
WHERE book_id = 4;

-- Check the updated information
SELECT * FROM book_availability ORDER BY book_id;
SELECT * FROM loans
WHERE loan_id IN (5, 7, 8);
