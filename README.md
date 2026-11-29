# Library Management System (SQL)

This is a small library database written in simple SQL. It keeps track of books, authors, members and loans **who borrowed what, and when it has to come back.**

I made it to practice the SQL basics for example by creating tables, keys, joins, GROUP BY and so on. I made sure to keep everything in one file and keep it simple, so it should be easier to understand the general idea of what I was trying to do.

## Tables

| Table | What it stores |
|-------|----------------|
| `authors` | name and country of each author |
| `books` | title, author, genre, year and how many copies the library owns |
| `members` | people registered at the library |
| `loans` | every time a member borrows a book `return_date` stays empty until the book comes back |

How they are connected:

- one author can have many books
- one book can be borrowed many times
- one member can have many loans

There is also a view called `book_availability` that shows how many copies of each book are on the shelf right now.

## What's in the file

`library_management.sql` is split into four parts:

1. **Create the tables** - the 4 tables and the view
2. **Sample data** - 10 authors, 14 books, 8 members and 17 loans
3. **Queries** - 15 queries, like searching for a book, overdue books, most borrowed books and members who never borrowed anything
4. **Borrowing and returning** - adding a member and a book, borrowing, returning, renewing a loan and deleting a book

## How to run it

Run the whole file from top to bottom. It drops the tables first and creates them again, so you can run it as many times as you want.

Tested on SQLite and PostgreSQL. It only uses standard SQL, so MySQL should work too.

**SQLite**

    sqlite3 library.db
    .headers on
    .mode column
    .read library_management.sql

**MySQL**

    CREATE DATABASE library;
    USE library;
    SOURCE library_management.sql;

**PostgreSQL**

    createdb library
    psql -d library -f library_management.sql

You can also paste the file into MySQL Workbench, DB Browser for SQLite, pgAdmin or any online SQL editor and run it there.

## Example

Top 5 most borrowed books (query 10):

    SELECT b.title, COUNT(l.loan_id) AS times_borrowed
    FROM books b
    JOIN loans l ON l.book_id = b.book_id
    GROUP BY b.book_id, b.title
    ORDER BY times_borrowed DESC, b.title
    LIMIT 5;

| title | times_borrowed |
|-------|----------------|
| 1984 | 4 |
| The Hobbit | 3 |
| Clean Code | 2 |
| The Alchemist | 2 |
| Crime and Punishment | 1 |

## SQL concepts used

- `CREATE TABLE` with `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE` and `DEFAULT`
- `INSERT`, `UPDATE`, `DELETE`
- `JOIN` and `LEFT JOIN`
- `WHERE`, `LIKE`, `IS NULL`
- `GROUP BY`, `HAVING`, `COUNT`, `SUM`
- `ORDER BY` and `LIMIT`
- subqueries
- a view

## Notes

- The ids are typed in by hand instead of using `AUTO_INCREMENT` or `SERIAL`. Every database does auto increment differently and I wanted the same file to run everywhere.
- Dates are written as `YYYY-MM-DD`.
- SQLite doesn't check foreign keys by default. Run `PRAGMA foreign_keys = ON;` first if you want it to.
- The overdue query uses `CURRENT_DATE`, so its result depends on the day you run it.

## Ideas for later

- fines for late returns
- reservations (a waiting list when all copies are out)
- a table for library staff
- triggers or stored procedures (left out because they're written differently in every database)
