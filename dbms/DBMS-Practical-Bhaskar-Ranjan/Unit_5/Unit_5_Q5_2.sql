-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers
-- Platform: PostgreSQL

DROP TABLE IF EXISTS Product_Audit, Product CASCADE;

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(60) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE Product_Audit (
    audit_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INT,
    operation_type VARCHAR(10) NOT NULL,
    old_price NUMERIC(10,2),
    new_price NUMERIC(10,2),
    old_stock INT,
    new_stock INT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(100) DEFAULT CURRENT_USER
);

CREATE OR REPLACE FUNCTION record_product_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO Product_Audit
            (product_id, operation_type, old_price, new_price,
             old_stock, new_stock, changed_by)
        VALUES
            (OLD.product_id, 'UPDATE', OLD.price, NEW.price,
             OLD.stock, NEW.stock, CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO Product_Audit
            (product_id, operation_type, old_price, new_price,
             old_stock, new_stock, changed_by)
        VALUES
            (OLD.product_id, 'DELETE', OLD.price, NULL,
             OLD.stock, NULL, CURRENT_USER);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER product_audit_trigger
AFTER UPDATE OR DELETE ON Product
FOR EACH ROW
EXECUTE FUNCTION record_product_change();

INSERT INTO Product VALUES
(1, 'Keyboard', 800.00, 20),
(2, 'Mouse', 400.00, 30);

-- Trigger records old and new values after this update.
UPDATE Product SET price = 850.00, stock = 18 WHERE product_id = 1;

-- Trigger records the deleted product's old values.
DELETE FROM Product WHERE product_id = 2;

SELECT audit_id, product_id, operation_type,
       old_price, new_price, old_stock, new_stock,
       changed_at, changed_by
FROM Product_Audit
ORDER BY audit_id;

-- Role/permission demonstration (run by a database administrator):
-- CREATE ROLE inventory_manager;
-- CREATE ROLE read_only_auditor;
-- GRANT SELECT, INSERT, UPDATE ON Product TO inventory_manager;
-- GRANT SELECT ON Product, Product_Audit TO read_only_auditor;
-- REVOKE DELETE ON Product FROM inventory_manager;
-- Role creation/GRANT commands may require suitable privileges.
