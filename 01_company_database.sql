-- ==========================================
-- PROJECT 1: COMPANY DATABASE & ANALYTICS
-- ==========================================

DROP TABLE IF EXISTS salary_audit_log CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

-- 1. Δημιουργία Πινάκων
CREATE TABLE departments (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    salary NUMERIC(10, 2),
    hire_date DATE DEFAULT CURRENT_DATE,
    department_id INT REFERENCES departments(id)
);

-- 2. Εισαγωγή Δεδομένων
INSERT INTO departments (name) VALUES 
    ('Πληροφορική'),
    ('Μάρκετινγκ'),
    ('Λογιστήριο');

INSERT INTO employees (first_name, last_name, email, salary, department_id, hire_date) VALUES 
    ('Γιώργος', 'Παπαδόπουλος', 'gpapadopoulos@example.com', 1250.00, 1, '2023-01-10'),
    ('Μαρία', 'Νικολάου', 'mnikolaou@example.com', 1400.50, 2, '2023-02-15'),
    ('Κώστας', 'Δημητρίου', 'kdimitriou@example.com', 1100.00, NULL, '2023-03-01'),
    ('Νίκος', 'Οικονόμου', 'nikos.oik@example.com', 1650.00, 1, '2023-01-15'),
    ('Ελένη', 'Βασιλείου', 'eleni.vas@example.com', 1350.00, 2, '2023-03-20'),
    ('Ανδρέας', 'Γεωργίου', 'andreas.g@example.com', 950.00, 3, '2023-06-10'),
    ('Χριστίνα', 'Αθανασίου', 'christina.ath@example.com', 1800.00, 1, '2022-11-01'),
    ('Δημήτρης', 'Καρράς', 'dkarras@example.com', 1150.50, 3, '2023-08-05'),
    ('Σοφία', 'Μανώλη', 'sofia.man@example.com', 1500.00, 2, '2022-05-18'),
    ('Αλέξανδρος', 'Σταύρου', 'alex.stavrou@example.com', 2100.00, 1, '2021-09-12'),
    ('Ιωάννα', 'Παπάζογλου', 'ioanna.pap@example.com', 1050.00, 2, '2024-01-10'),
    ('Παναγιώτης', 'Ράπτης', 'panos.raptis@example.com', 1250.00, 3, '2023-04-22'),
    ('Κατερίνα', 'Σιδέρη', 'kat.sideri@example.com', 1720.00, 1, '2022-12-01'),
    ('Βασίλης', 'Λάμπρου', 'vlabrou@example.com', 1420.00, 2, '2023-10-15'),
    ('Ευγενία', 'Φωτίου', 'evgenia.fot@example.com', 1900.00, 3, '2021-04-03'),
    ('Στέφανος', 'Κωνσταντίνου', 'stef.kon@example.com', 980.00, NULL, '2024-02-01'),
    ('Αγγελική', 'Ζήση', 'aggeliki.zisi@example.com', 1300.00, 1, '2023-07-19'),
    ('Χάρης', 'Μιχαηλίδης', 'charis.mich@example.com', 1600.00, NULL, '2023-11-28');

-- 3. Ευρετήρια (Indexes) & Όψεις (Views)
CREATE INDEX idx_employees_last_name ON employees(last_name);

CREATE OR REPLACE VIEW employee_summary_view AS
SELECT 
    e.id,
    e.first_name || ' ' || e.last_name AS full_name,
    COALESCE(d.name, 'Χωρίς Τμήμα') AS department,
    e.salary,
    e.hire_date
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id;

-- 4. Αυτοματισμός Ιστορικού Μισθών (Trigger & Function)
CREATE TABLE salary_audit_log (
    log_id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    old_salary NUMERIC(10, 2),
    new_salary NUMERIC(10, 2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_salary_change()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO salary_audit_log (employee_id, old_salary, new_salary)
        VALUES (OLD.id, OLD.salary, NEW.salary);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
EXECUTE FUNCTION log_salary_change();

-- 5. Προχωρημένα Αναλυτικά Ερωτήματα (CTE & Window Functions)
WITH department_averages AS (
    SELECT department_id, ROUND(AVG(salary), 2) AS avg_dept_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT 
    e.first_name,
    e.last_name,
    d.name AS department,
    e.salary,
    da.avg_dept_salary,
    DENSE_RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) AS rank_in_dept
FROM employees e
INNER JOIN departments d ON e.department_id = d.id
INNER JOIN department_averages da ON e.department_id = da.department_id
WHERE e.salary > da.avg_dept_salary;