-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 4
-- Question Number: 4.3
-- Practical Title: Transaction Schedule & Concurrency Control
-- Platform: PostgreSQL

DROP TABLE IF EXISTS Bank_Account;
CREATE TABLE Bank_Account (
    account_id INT PRIMARY KEY,
    account_holder VARCHAR(60) NOT NULL,
    balance NUMERIC(12,2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO Bank_Account VALUES (1, 'Aman', 5000.00);

-- Transaction example 1: successful transfer-like balance update.
BEGIN;
UPDATE Bank_Account SET balance = balance - 500 WHERE account_id = 1;
UPDATE Bank_Account SET balance = balance + 500 WHERE account_id = 1;
COMMIT;

SELECT * FROM Bank_Account;

-- Transaction example 2: demonstrate ROLLBACK.
BEGIN;
UPDATE Bank_Account SET balance = balance - 1000 WHERE account_id = 1;
SELECT * FROM Bank_Account;
ROLLBACK;

-- Verify that rollback restored the committed balance.
SELECT * FROM Bank_Account;

-- Schedule concept for a lost update (illustrative):
-- Initial X = 5000
-- T1 reads X=5000; T2 reads X=5000
-- T1 writes X=4500; T2 writes X=4000
-- T1's update is overwritten: the 500 deduction is lost.
-- A corrected approach uses row locking, e.g.:
BEGIN;
SELECT balance FROM Bank_Account WHERE account_id = 1 FOR UPDATE;
UPDATE Bank_Account SET balance = balance - 100 WHERE account_id = 1;
COMMIT;

-- ACID:
-- Atomicity: all transaction statements succeed or are rolled back.
-- Consistency: constraints preserve valid data.
-- Isolation: concurrent transactions do not interfere improperly.
-- Durability: committed changes persist.
