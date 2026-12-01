# 📚 Library Management System

A relational database project built using **PostgreSQL and Python** to manage books, authors, library members, and borrowing records.

## 🛠️ Tech Stack

- **Database:** PostgreSQL
- **Language:** Python
- **Database Connector:** Psycopg2
- **Tool:** pgAdmin 4, VS Code

## 🗂️ Database Architecture

The database consists of five normalized tables with primary keys, foreign keys, and relational constraints.


ER Diagram
    BOOKS ||--o{ BOOK_AUTHORS : has
    AUTHORS ||--o{ BOOK_AUTHORS : writes
    BOOKS ||--o{ BORROWINGS : borrowed
    MEMBERS ||--o{ BORROWINGS : makes

    BOOKS {
        int book_id PK
        varchar title
        varchar isbn
        int published_year
        int total_copies
        int available_copies
    }

    AUTHORS {
        int author_id PK
        varchar author_name
    }

    BOOK_AUTHORS {
        int book_id PK, FK
        int author_id PK, FK
    }

    MEMBERS {
        int member_id PK
        varchar full_name
        varchar email
        date join_date
    }

    BORROWINGS {
        int borrowing_id PK
        int book_id FK
        int member_id FK
        date borrow_date
        date due_date
        date return_date
    }
```

## ✨ Key Features

- Relational database design with many-to-many relationships.
- CRUD operations and sample data management.
- SQL JOINs, subqueries, and aggregate queries.
- Overdue book tracking and borrowing statistics.
- Transaction-based book borrowing and returning.
- Indexing and query analysis using `EXPLAIN ANALYZE`.
- Python integration with parameterized SQL queries.

## 📁 Project Structure

```text
Library_Management_System/
│
├── 01_create_tables.sql
├── 02_insert_data.sql
├── 03_queries.sql
├── 04_transactions.sql
├── 05_optimization.sql
├── library.py
├── Project_Report.pdf
└── README.md
```

## 🚀 Getting Started

**1. Clone the repository**

```bash
git clone <your-repository-url>
cd Library_Management_System
```

**2. Install dependency**

```bash
pip install psycopg2-binary
```

**3. Create the database**

```sql
CREATE DATABASE library_management;
```

**4. Execute SQL files in pgAdmin 4** in the numbered order (01–05).

**5. Set your PostgreSQL password (PowerShell)**

```powershell
$env:LIBRARY_DB_PASSWORD="your_password"
```

**6. Run Python**

```bash
python library.py
```

## 👩‍💻 Author

**Rahul Ruidas**

PostgreSQL | Python

