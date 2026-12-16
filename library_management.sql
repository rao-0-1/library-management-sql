-- Create the database
CREATE library_management;

USE library_management;

-- This allows the script to be run again
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS authors;

-- Create authors table
CREATE TABLE authors (
author_id INT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
country VARCHAR(50)
);

-- Create books table
CREATE TABLE books (
book_id INT PRIMARY KEY,
title VARCHAR(100) NOT NULL,
author_id INT NOT NULL,
genre VARCHAR(50),
copies INT NOT NULL CHECK (copies >= 0),
FOREIGN KEY (author_id)
REFERENCES authors(author_id)
);

-- Create members table
CREATE TABLE members (
member_id INT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) NOT NULL UNIQUE
);

-- Create loans table
CREATE TABLE loans (
loan_id INT PRIMARY KEY,
book_id INT NOT NULL,
member_id INT NOT NULL,
loan_date DATE NOT NULL,
return_date DATE,
FOREIGN KEY (book_id)
REFERENCES books(book_id),
FOREIGN KEY (member_id)
REFERENCES members(member_id),
CHECK (return_date IS NULL OR return_date >= loan_date)
);

-- Add authors
INSERT INTO authors VALUES
(1, 'George Orwell', 'United Kingdom'),
(2, 'J.K. Rowling', 'United Kingdom'),
(3, 'Jane Austen', 'United Kingdom');

-- Add books
INSERT INTO books VALUES
(1, '1984', 1, 'Classic', 3),
(2, 'Animal Farm', 1, 'Classic', 2),
(3, 'Harry Potter', 2, 'Fantasy', 4),
(4, 'Pride and Prejudice', 3, 'Romance', 2),
(5, 'Emma', 3, 'Romance', 3);

-- Add members
INSERT INTO members VALUES
(1, 'Ali', 'ali@email.com'),
(2, 'Sara', 'sara@email.com'),
(3, 'John', 'john@email.com'),
(4, 'Emma', 'emma@email.com');

-- Add loans
INSERT INTO loans VALUES
(1, 1, 1, '2026-11-01', '2026-11-10'),
(2, 3, 2, '2026-11-03', NULL),
(3, 2, 3, '2026-11-05', '2026-11-12'),
(4, 4, 1, '2026-11-08', NULL),
(5, 5, 4, '2026-11-09', NULL);

-- First query shows all the books
SELECT * FROM books;

-- Second query shows all the members
SELECT * FROM members;

-- Third query shows the books with the authors
SELECT
books.title,
authors.name AS author
FROM books
JOIN authors
ON books.author_id = authors.author_id;

-- Fourth query shows the current loans
SELECT
members.name AS member,
books.title AS book,
loans.loan_date
FROM loans, JOIN members, ON loans.member_id = members.member_id
JOIN books, ON loans.book_id = books.book_id, WHERE loans.return_date IS NULL;

-- Fifth query count the total genre
SELECT
genre, COUNT(*) AS number_of_books
FROM books
GROUP BY genre;

-- Sixth query updates the members email
UPDATE members
SET email = 'ali.new@email.com'
WHERE member_id = 1;
SELECT * FROM members;

-- Seventh query deletes a loan
DELETE FROM loans
WHERE loan_id = 5;
SELECT * FROM loans;

-- Eight query counts the total members
SELECT COUNT(*) AS total_members
FROM members;

-- Ninth query select the books from the author 'George Orwell'
SELECT books.title
FROM books
JOIN authors
ON books.author_id = authors.author_id
WHERE authors.name = 'George Orwell';

-- Tenth query shows all the loans
SELECT * FROM loans;
