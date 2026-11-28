import psycopg

# Στοιχεία σύνδεσης με την PostgreSQL (αντικαταστήστε το YOUR_PASSWORD)
conn_info = "dbname=postgres user=postgres password=YOUR_PASSWORD host=localhost port=5432"

with psycopg.connect(conn_info) as conn:
    with conn.cursor() as cur:
        # Ασφαλής εισαγωγή με Parameterized Query
        insert_query = """
            INSERT INTO employees (first_name, last_name, email, salary, department_id)
            VALUES (%s, %s, %s, %s, %s)
            ON CONFLICT (email) DO NOTHING;
        """
        cur.execute(insert_query, ('Μάριος', 'Αντωνίου', 'marios.ant@example.com', 1550.00, 1))
        conn.commit()
        
        # Ανάκτηση κορυφαίων μισθών από το View
        cur.execute("SELECT full_name, department, salary FROM employee_summary_view ORDER BY salary DESC LIMIT 5;")
        rows = cur.fetchall()
        
        print("--- Top 5 Μισθοί Εταιρείας ---")
        for row in rows:
            print(f"Όνομα: {row[0]} | Τμήμα: {row[1]} | Μισθός: {row[2]}€")