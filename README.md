# Library Management System (SQL)

## About My Project

I made this SQL project for a better understanding on how a library system works and what my idea for making
this may be implemented on how it can be reflected on my skills.

## Tables

My project has four tables.

**authors**

Stores author names and countries.

**books**

Stores book names and information about each book.

**members**

Stores information about library members.

**loans**

Stores information about books that members borrowed the tables are connected so the library can keep track of books and who borrows them and I also made a view called `book_availability` to show how many books are available.

## What's in the File

My SQL file is called `library_management.sql`.

It includes:

1. Creating the tables.
2. Adding sample information.
3. 15 SQL queries.
4. Adding books and members and recording borrowed and returned books.

(I added 10 authors 14 books 8 members and 17 loans to test the project.)

## How to Run

You can open the SQL file using a database program I tested it with MySQL.

**MySQL**

```sql
CREATE DATABASE library;
USE library;
SOURCE library_management.sql;
```

Run the file from top to bottom, it also deletes the old tables and creates them again so you can start fresh each time.

## Example

I created a query to show the five most borrowed books.

```sql
SELECT b.title, COUNT(l.loan_id) AS times_borrowed
FROM books b
JOIN loans l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC, b.title
LIMIT 5;
```

This query shows which books are borrowed the most.

## What I Learned

While making this project I learned how to:

- Create tables
- Add information
- Update and delete information
- Use primary and foreign keys
- Connect tables using JOIN
- Search for information
- Count and group information
- Use SQL queries

## Notes

- I entered the IDs myself.
- Dates are written as YYYY-MM-DD format.
- The overdue books query changes depending on the date.

## Future Improvements

In the future I would like to add:

- Fines for late books
- Book reservations
- Library staff information
- More SQL features

## Final Thoughts

Can be done better but so far I am proud of what my achievement of this was accomplished.

---

Created by Rao Muhammad Ibrahim
