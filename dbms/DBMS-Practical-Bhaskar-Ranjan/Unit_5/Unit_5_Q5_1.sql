-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 5
-- Question Number: 5.1
-- Practical Title: PL/pgSQL Stored Procedure & Function Toolkit
-- Platform: PostgreSQL

DROP TABLE IF EXISTS Salary_Transaction, Employee CASCADE;

CREATE TABLE Employee (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(60) NOT NULL,
    dept_name VARCHAR(50) NOT NULL,
    basic_pay NUMERIC(10,2) NOT NULL CHECK (basic_pay >= 0),
    allowance NUMERIC(10,2) NOT NULL CHECK (allowance >= 0),
    deduction NUMERIC(10,2) NOT NULL CHECK (deduction >= 0)
);

CREATE TABLE Salary_Transaction (
    transaction_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id INT NOT NULL REFERENCES Employee(employee_id),
    pay_month DATE NOT NULL,
    net_salary NUMERIC(10,2) NOT NULL,
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (employee_id, pay_month)
);

INSERT INTO Employee VALUES
(1, 'Aman', 'IT', 25000, 5000, 2000),
(2, 'Neha', 'IT', 30000, 4000, 2500),
(3, 'Ravi', 'HR', 22000, 3000, 1000);

CREATE OR REPLACE FUNCTION calculate_net_salary(
    p_basic NUMERIC, p_allowance NUMERIC, p_deduction NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_basic < 0 OR p_allowance < 0 OR p_deduction < 0 THEN
        RAISE EXCEPTION 'Salary values cannot be negative';
    END IF;
    RETURN p_basic + p_allowance - p_deduction;
END;
$$;

CREATE OR REPLACE PROCEDURE process_department_payroll(
    p_department VARCHAR, p_pay_month DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    emp RECORD;
    v_net NUMERIC(10,2);
BEGIN
    FOR emp IN
        SELECT * FROM Employee WHERE dept_name = p_department
    LOOP
        v_net := calculate_net_salary(emp.basic_pay, emp.allowance, emp.deduction);

        INSERT INTO Salary_Transaction(employee_id, pay_month, net_salary)
        VALUES (emp.employee_id, date_trunc('month', p_pay_month)::date, v_net)
        ON CONFLICT (employee_id, pay_month)
        DO UPDATE SET net_salary = EXCLUDED.net_salary,
                      processed_at = CURRENT_TIMESTAMP;
    END LOOP;
END;
$$;

-- Test the function.
SELECT calculate_net_salary(25000, 5000, 2000) AS net_salary;

-- Process payroll for IT department.
CALL process_department_payroll('IT', DATE '2026-12-01');

SELECT e.employee_name, e.dept_name, s.pay_month, s.net_salary
FROM Salary_Transaction s
JOIN Employee e ON s.employee_id = e.employee_id
ORDER BY e.employee_id;

-- Invalid function test (run separately; expected exception):
-- SELECT calculate_net_salary(-100, 0, 0);
