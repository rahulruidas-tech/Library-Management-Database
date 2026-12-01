
import psycopg2
from getpass import getpass

try:
    password = getpass("Enter PostgreSQL password: ")

    conn = psycopg2.connect(
        host="localhost",
        database="library_management",
        user="postgres",
        password=password,
        port=5432
    )

    print("\nDatabase connected successfully!")

    cur = conn.cursor()

    author_name = "J. K. Rowling"

    query = """
        SELECT b.book_id, b.title, a.author_name
        FROM books b
        JOIN book_authors ba ON b.book_id = ba.book_id
        JOIN authors a ON ba.author_id = a.author_id
        WHERE a.author_name = %s;
    """

    cur.execute(query, (author_name,))

    rows = cur.fetchall()

    print("\nBooks by:", author_name)
    print("-" * 55)

    if rows:
        for book_id, title, author in rows:
            print("Book ID:", book_id)
            print("Title:", title)
            print("Author:", author)
            print("-" * 55)
    else:
        print("No books found for this author.")

    cur.close()
    conn.close()

    print("\nDatabase connection closed.")

except psycopg2.OperationalError as e:
    print("\nDatabase connection failed!")
    print("Error:", e)

except psycopg2.Error as e:
    print("\nDatabase query error!")
    print("Error:", e)
