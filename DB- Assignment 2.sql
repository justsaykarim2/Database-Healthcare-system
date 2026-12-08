/* ===================== 2. SAMPLE DATA ===================== */

INSERT INTO categories (category_name, description) VALUES
 ('Antibiotics',           'Medicines that treat bacterial infections'),
 ('Analgesics',            'Pain and fever relief'),
 ('Antimalarials',         'Prevention and treatment of malaria'),
 ('Vitamins & Supplements','Vitamins, minerals and rehydration products'),
 ('Antihypertensives',     'Medicines for high blood pressure'),
 ('Antidiabetics',         'Medicines for diabetes'),
 ('Cold & Cough',          'Cough syrups and cold remedies'),
 ('Dermatology',           'Skin creams and ointments');          -- no medicines yet

INSERT INTO suppliers (supplier_name, phone, email, address) VALUES
 ('Freetown Medical Supplies',  '+23276100001', 'info@fms.sl',           '12 Siaka Stevens St, Freetown'),
 ('Sierra Pharma Distributors', '+23277200002', 'sales@sierrapharma.sl', '45 Wilkinson Rd, Freetown'),
 ('West Africa Health Imports', '+23278300003', 'orders@wahi.com',       '8 Cline Town, Freetown'),
 ('Bo Pharma Wholesale',        '+23279400004', 'bo@bopharma.sl',        '3 Tikonko Rd, Bo');   -- supplies nothing yet

-- stock_quantity already reflects the sample sales below
INSERT INTO medicines
 (medicine_name, category_id, supplier_id, unit_price, stock_quantity, reorder_level, expiry_date) VALUES
 ('Amoxicillin 500mg Capsules',        1, 1, 25.00, 197, 50,  '2028-03-31'),
 ('Ciprofloxacin 500mg Tablets',       1, 2, 30.00, 118, 40,  '2027-11-30'),
 ('Paracetamol 500mg Tablets',         2, 1,  5.00, 480, 100, '2028-06-30'),
 ('Ibuprofen 400mg Tablets',           2, 2,  8.00, 291, 80,  '2027-12-31'),
 ('Coartem (Artemether/Lumefantrine)', 3, 3, 45.00, 147, 60,  '2028-01-31'),
 ('Artesunate Injection 60mg',         3, 3, 90.00,  31, 30,  '2027-09-30'),
 ('Vitamin C 1000mg',                  4, 1, 12.00, 247, 50,  '2028-09-30'),
 ('Multivitamin Tablets',              4, 2, 15.00, 177, 50,  '2028-05-31'),
 ('Amlodipine 5mg Tablets',            5, 3, 20.00,  89, 40,  '2028-02-29'),
 ('Metformin 500mg Tablets',           6, 1, 18.00,  17, 40,  '2027-10-31'),   -- low stock
 ('Oral Rehydration Salts',            4, 2,  3.00, 400, 100, '2028-04-30'),
 ('Cough Syrup 100ml',                 7, 1, 22.00,  15, 20,  '2026-06-30');   -- expired

INSERT INTO customers (full_name, phone, address) VALUES
 ('Kadiatu Koroma', '+23276500001', 'Wellington, Freetown'),
 ('Abdul Jalloh',   '+23277500002', 'Kissy, Freetown'),
 ('Mariama Turay',  '+23278500003', 'Hill Station, Freetown'),
 ('Alhaji Kamara',  '+23279500004', 'Lumley, Freetown'),
 ('Hawa Sankoh',    '+23230500005', 'Congo Cross, Freetown'),
 ('Sorie Mansaray', '+23231500006', 'Goderich, Freetown');                     -- no purchases yet

INSERT INTO employees (full_name, role, phone, hire_date) VALUES
 ('Aminata Kamara',  'Pharmacist',   '+23276600001', '2022-03-15'),
 ('Mohamed Sesay',   'Cashier',      '+23277600002', '2023-01-10'),
 ('Fatmata Bangura', 'Pharmacist',   '+23278600003', '2021-09-01'),
 ('Ibrahim Conteh',  'Store Keeper', '+23279600004', '2024-02-20');

INSERT INTO sales (customer_id, employee_id, sale_date, payment_method) VALUES
 (1,    1, '2026-10-03 10:15', 'Cash'),
 (2,    2, '2026-10-05 14:30', 'Mobile Money'),
 (3,    1, '2026-10-12 09:45', 'Cash'),
 (NULL, 2, '2026-10-18 16:20', 'Cash'),          -- walk-in customer
 (1,    3, '2026-11-02 11:05', 'Card'),
 (4,    1, '2026-11-08 13:40', 'Mobile Money'),
 (5,    3, '2026-11-15 15:10', 'Cash'),
 (2,    2, '2026-11-19 10:00', 'Cash');

-- (sale_id, medicine_id, quantity, unit_price)
INSERT INTO sale_items (sale_id, medicine_id, quantity, unit_price) VALUES
 (1, 3, 10,  5.00), (1, 7, 2, 12.00),
 (2, 5, 2,  45.00), (2, 3, 6,  5.00),
 (3, 9, 1,  20.00), (3, 10, 3, 18.00),
 (4, 4, 5,   8.00), (4, 7, 1, 12.00),
 (5, 1, 3,  25.00), (5, 4, 4,  8.00), (5, 8, 2, 15.00),
 (6, 6, 1,  90.00), (6, 5, 1, 45.00),
 (7, 10, 5, 18.00), (7, 2, 2, 30.00),
 (8, 3, 4,   5.00), (8, 8, 1, 15.00);

-- Fill each invoice total from its lines
UPDATE sales s
   SET total_amount = (SELECT COALESCE(SUM(si.line_total), 0)
                         FROM sale_items si
                        WHERE si.sale_id = s.sale_id);

-- Check: row count of every table
SELECT 'categories' AS table_name, COUNT(*) AS total_rows FROM categories
UNION ALL SELECT 'suppliers',  COUNT(*) FROM suppliers
UNION ALL SELECT 'medicines',  COUNT(*) FROM medicines
UNION ALL SELECT 'customers',  COUNT(*) FROM customers
UNION ALL SELECT 'employees',  COUNT(*) FROM employees
UNION ALL SELECT 'sales',      COUNT(*) FROM sales/* ===================== 3. ADVANCED SQL QUERIES ===================== */

-- Q1: Monthly revenue and change from the previous month
WITH monthly_sales AS (
    SELECT DATE_TRUNC('month', sale_date) AS sales_month,
           COUNT(*)          AS number_of_sales,
           SUM(total_amount) AS revenue
      FROM sales
     GROUP BY DATE_TRUNC('month', sale_date)
)
SELECT TO_CHAR(sales_month, 'Mon YYYY') AS month,
       number_of_sales,
       revenue,
       revenue - LAG(revenue) OVER (ORDER BY sales_month) AS change_from_previous_month
  FROM monthly_sales
 ORDER BY sales_month;

-- Q2: Medicines priced above the average of their own category
SELECT m.medicine_name,
       c.category_name,
       m.unit_price,
       ROUND((SELECT AVG(m2.unit_price) FROM medicines m2
               WHERE m2.category_id = m.category_id), 2) AS category_average_price
  FROM medicines m
  INNER JOIN categories c ON c.category_id = m.category_id
 WHERE m.unit_price > (SELECT AVG(m2.unit_price) FROM medicines m2
                        WHERE m2.category_id = m.category_id)
 ORDER BY c.category_name, m.unit_price DESC;
/* ===================== 4. JOINS ===================== */

-- Q3 (INNER JOIN): Full invoice detail - who sold what to whom
SELECT s.sale_id,
       s.sale_date::DATE AS sale_date,
       COALESCE(c.full_name, 'Walk-in Customer') AS customer,
       e.full_name AS sold_by,
       m.medicine_name,
       si.quantity,
       si.unit_price,
       si.line_total
  FROM sales s
  INNER JOIN sale_items si ON si.sale_id    = s.sale_id
  INNER JOIN medicines  m  ON m.medicine_id = si.medicine_id
  INNER JOIN employees  e  ON e.employee_id = s.employee_id
  LEFT  JOIN customers  c  ON c.customer_id = s.customer_id
 ORDER BY s.sale_id, m.medicine_name;

-- Q4 (LEFT JOIN): Medicines that have NEVER been sold
SELECT m.medicine_id, m.medicine_name, m.stock_quantity, m.expiry_date
  FROM medicines m
  LEFT JOIN sale_items si ON si.medicine_id = m.medicine_id
 WHERE si.sale_item_id IS NULL
 ORDER BY m.medicine_name;

-- Q5 (LEFT JOIN): Total spent by every customer, including those who never bought
SELECT c.customer_id,
       c.full_name,
       COUNT(s.sale_id) AS number_of_purchases,
       COALESCE(SUM(s.total_amount), 0) AS total_spent
  FROM customers c
  LEFT JOIN sales s ON s.customer_id = c.customer_id
 GROUP BY c.customer_id, c.full_name
 ORDER BY total_spent DESC;

-- Q6 (RIGHT JOIN): Medicines per category, including categories with none
SELECT c.category_name,
       COUNT(m.medicine_id) AS number_of_medicines,
       COALESCE(SUM(m.stock_quantity), 0) AS total_units_in_stock
  FROM medicines m
  RIGHT JOIN categories c ON c.category_id = m.category_id
 GROUP BY c.category_name
 ORDER BY number_of_medicines DESC, c.category_name;

-- Q7 (RIGHT JOIN): Medicines per supplier, including suppliers who supply nothing
SELECT s.supplier_name,
       s.phone,
       COUNT(m.medicine_id) AS medicines_supplied
  FROM medicines m
  RIGHT JOIN suppliers s ON s.supplier_id = m.supplier_id
 GROUP BY s.supplier_id, s.supplier_name, s.phone
 ORDER BY medicines_supplied DESC;

-- Q8 (INNER JOIN): Revenue and number of sales per employee
SELECT e.full_name,
       e.role,
       COUNT(DISTINCT s.sale_id) AS sales_made,
       SUM(s.total_amount)       AS revenue_generated
  FROM employees e
  INNER JOIN sales s ON s.employee_id = e.employee_id
 GROUP BY e.employee_id, e.full_name, e.role
 ORDER BY revenue_generated DESC;
/* ===================== 5. VIEWS ===================== */

/* VIEW 1: vw_current_stock_report
   Purpose: shows a status (OK, LOW STOCK, OUT OF STOCK, EXPIRED) for every
   medicine, so the pharmacist knows what to reorder. */
CREATE OR REPLACE VIEW vw_current_stock_report AS
SELECT m.medicine_id,
       m.medicine_name,
       c.category_name,
       s.supplier_name,
       m.stock_quantity,
       m.reorder_level,
       m.expiry_date,
       CASE
           WHEN m.expiry_date < CURRENT_DATE        THEN 'EXPIRED'
           WHEN m.stock_quantity = 0                THEN 'OUT OF STOCK'
           WHEN m.stock_quantity <= m.reorder_level THEN 'LOW STOCK'
           ELSE 'OK'
       END AS stock_status
  FROM medicines m
  INNER JOIN categories c ON c.category_id = m.category_id
  INNER JOIN suppliers  s ON s.supplier_id = m.supplier_id;

-- Run the view
SELECT * FROM vw_current_stock_report ORDER BY stock_status, medicine_name;

-- Use the view: only items that need attention
SELECT medicine_name, supplier_name, stock_quantity, reorder_level, stock_status
  FROM vw_current_stock_report
 WHERE stock_status <> 'OK';


/* VIEW 2: vw_customer_purchase_summary
   Purpose: shows how many purchases each customer made, how much they spent
   and their last purchase date (useful for loyalty offers). */
CREATE OR REPLACE VIEW vw_customer_purchase_summary AS
SELECT c.customer_id,
       c.full_name,
       c.phone,
       COUNT(DISTINCT s.sale_id)        AS total_purchases,
       COALESCE(SUM(s.total_amount), 0) AS total_spent,
       MAX(s.sale_date)::DATE           AS last_purchase_date
  FROM customers c
  LEFT JOIN sales s ON s.customer_id = c.customer_id
 GROUP BY c.customer_id, c.full_name, c.phone;

-- Run the view
SELECT * FROM vw_customer_purchase_summary ORDER BY total_spent DESC;


/* VIEW 3: vw_sales_details
   Purpose: one ready-made report of every invoice line, so managers do not
   have to rewrite the multi-table join each time. */
CREATE OR REPLACE VIEW vw_sales_details AS
SELECT s.sale_id,
       s.sale_date,
       COALESCE(c.full_name, 'Walk-in Customer') AS customer_name,
       e.full_name AS employee_name,
       m.medicine_name,
       si.quantity,
       si.unit_price,
       si.line_total,
       s.payment_method
  FROM sales s
  INNER JOIN sale_items si ON si.sale_id    = s.sale_id
  INNER JOIN medicines  m  ON m.medicine_id = si.medicine_id
  INNER JOIN employees  e  ON e.employee_id = s.employee_id
  LEFT  JOIN customers  c  ON c.customer_id = s.customer_id;


SELECT * FROM vw_sales_details ORDER BY sale_id, medicine_name;





/* ===================== 6. STORED PROCEDURES ===================== */

/* PROCEDURE 1: sp_process_sale
   Purpose: processes one complete sale (one or many medicines) in a single call.
   It checks the inputs, creates the invoice and adds each medicine.
   If anything fails, the whole sale is cancelled (rolled back).
   Usage: CALL sp_process_sale(customer_id, employee_id, 'Cash',
                               ARRAY[medicine_ids], ARRAY[quantities], NULL);
   The last parameter returns the new sale number. */
CREATE OR REPLACE PROCEDURE sp_process_sale(
    p_customer_id     INT,
    p_employee_id     INT,
    p_payment_method  VARCHAR,
    p_medicine_ids    INT[],
    p_quantities      INT[],
    INOUT p_sale_id   INT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_i      INT;
    v_total  NUMERIC(12,2);
BEGIN
    IF p_medicine_ids IS NULL OR array_length(p_medicine_ids, 1) IS NULL THEN
        RAISE EXCEPTION 'A sale must contain at least one medicine';
    END IF;

    IF array_length(p_medicine_ids, 1) <> COALESCE(array_length(p_quantities, 1), 0) THEN
        RAISE EXCEPTION 'Medicine list and quantity list must have the same length';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM employees
                    WHERE employee_id = p_employee_id AND is_active) THEN
        RAISE EXCEPTION 'Employee % does not exist or is not active', p_employee_id;
    END IF;

    IF p_customer_id IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
        RAISE EXCEPTION 'Customer % does not exist', p_customer_id;
    END IF;

    -- create the invoice
    INSERT INTO sales (customer_id, employee_id, payment_method)
    VALUES (p_customer_id, p_employee_id, p_payment_method)
    RETURNING sale_id INTO p_sale_id;

    -- add each medicine (the triggers in Step 7 check stock, reduce stock, update total)
    FOR v_i IN 1 .. array_length(p_medicine_ids, 1) LOOP
        INSERT INTO sale_items (sale_id, medicine_id, quantity)
        VALUES (p_sale_id, p_medicine_ids[v_i], p_quantities[v_i]);
    END LOOP;

    SELECT total_amount INTO v_total FROM sales WHERE sale_id = p_sale_id;
    RAISE NOTICE 'Sale % processed successfully. Total = % SLE', p_sale_id, v_total;
END;
$$;


/* PROCEDURE 2: sp_restock_medicine
   Purpose: adds newly delivered stock to a medicine and optionally updates
   its expiry date (used when a supplier delivers).
   Usage: CALL sp_restock_medicine(medicine_id, quantity, new_expiry_or_NULL); */
CREATE OR REPLACE PROCEDURE sp_restock_medicine(
    p_medicine_id  INT,
    p_quantity     INT,
    p_new_expiry   DATE DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION 'Restock quantity must be greater than zero';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM medicines WHERE medicine_id = p_medicine_id) THEN
        RAISE EXCEPTION 'Medicine % does not exist', p_medicine_id;
    END IF;

    UPDATE medicines
       SET stock_quantity = stock_quantity + p_quantity,
           expiry_date    = COALESCE(p_new_expiry, expiry_date)
     WHERE medicine_id = p_medicine_id;

    RAISE NOTICE 'Medicine % restocked with % unit(s)', p_medicine_id, p_quantity;
END;
$$;


/* ===================== 7. TRIGGERS ===================== */

/* TRIGGER 1: trg_validate_sale_item  (PREVENT AN INVALID OPERATION)
   Event  : INSERT on sale_items
   Timing : BEFORE (it must stop the row before it is saved)
   Action : Rejects the line if the medicine is expired or stock is too low.
            If no price is given, it copies the medicine's current price.
   Why    : Prevents selling expired or unavailable medicines. */
CREATE OR REPLACE FUNCTION fn_validate_sale_item()
RETURNS TRIGGER AS $$
DECLARE
    v_stock      INT;
    v_expiry     DATE;
    v_price      NUMERIC(10,2);
    v_name       VARCHAR(100);
    v_sale_date  DATE;
BEGIN
    SELECT stock_quantity, expiry_date, unit_price, medicine_name
      INTO v_stock, v_expiry, v_price, v_name
      FROM medicines
     WHERE medicine_id = NEW.medicine_id
       FOR UPDATE;

    SELECT sale_date::DATE INTO v_sale_date FROM sales WHERE sale_id = NEW.sale_id;

    IF v_expiry < v_sale_date THEN
        RAISE EXCEPTION 'Sale blocked: % expired on %', v_name, v_expiry;
    END IF;

    IF v_stock < NEW.quantity THEN
        RAISE EXCEPTION 'Sale blocked: only % unit(s) of % in stock, % requested',
                        v_stock, v_name, NEW.quantity;
    END IF;

    IF NEW.unit_price IS NULL THEN
        NEW.unit_price := v_price;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_sale_item
BEFORE INSERT ON sale_items
FOR EACH ROW EXECUTE FUNCTION fn_validate_sale_item();


/* TRIGGER 2: trg_reduce_stock  (AUTOMATICALLY UPDATE STOCK AFTER A SALE)
   Event  : INSERT on sale_items
   Timing : AFTER (the sale line is already saved and validated)
   Action : Subtracts the quantity sold from medicines.stock_quantity.
   Why    : Keeps stock accurate without manual updates. */
CREATE OR REPLACE FUNCTION fn_reduce_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE medicines
       SET stock_quantity = stock_quantity - NEW.quantity
     WHERE medicine_id = NEW.medicine_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON sale_items
FOR EACH ROW EXECUTE FUNCTION fn_reduce_stock();


/* TRIGGER 3: trg_update_sale_total  (AUTOMATICALLY UPDATE A TOTAL)
   Event  : INSERT, UPDATE or DELETE on sale_items
   Timing : AFTER (line_total must exist before it can be summed)
   Action : Recalculates sales.total_amount for that invoice.
   Why    : The invoice total always matches its lines. */
CREATE OR REPLACE FUNCTION fn_update_sale_total()
RETURNS TRIGGER AS $$
DECLARE
    v_sale_id INT;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_sale_id := OLD.sale_id;
    ELSE
        v_sale_id := NEW.sale_id;
    END IF;

    UPDATE sales
       SET total_amount = (SELECT COALESCE(SUM(line_total), 0)
                             FROM sale_items WHERE sale_id = v_sale_id)
     WHERE sale_id = v_sale_id;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_sale_total
AFTER INSERT OR UPDATE OR DELETE ON sale_items
FOR EACH ROW EXECUTE FUNCTION fn_update_sale_total();


/* TRIGGER 4: trg_medicines_updated_at  (AUTOMATICALLY UPDATE A TIMESTAMP)
   Event  : UPDATE on medicines
   Timing : BEFORE (the new row values can still be changed)
   Action : Sets updated_at to the current date and time.
   Why    : Shows when a medicine record was last changed. */
CREATE OR REPLACE FUNCTION fn_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_medicines_updated_at
BEFORE UPDATE ON medicines
FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();


/* TRIGGER 5: trg_audit_price_change  (RECORD CHANGES IN AN AUDIT TABLE)
   Event  : UPDATE of unit_price on medicines (only when the price changes)
   Timing : AFTER (the change has succeeded)
   Action : Saves old price, new price, user and time in price_audit_log.
   Why    : Managers can see who changed a price and when. */
CREATE OR REPLACE FUNCTION fn_audit_price_change()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO price_audit_log (medicine_id, old_price, new_price)
    VALUES (OLD.medicine_id, OLD.unit_price, NEW.unit_price);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_price_change
AFTER UPDATE OF unit_price ON medicines
FOR EACH ROW
WHEN (OLD.unit_price IS DISTINCT FROM NEW.unit_price)
EXECUTE FUNCTION fn_audit_price_change();

/* ===================== 8. TESTING ===================== */

-- ---------- TEST 1: Procedure sp_process_sale (successful sale) ----------
-- 1a. Stock BEFORE the sale
SELECT medicine_id, medicine_name, stock_quantity
  FROM medicines WHERE medicine_id IN (3, 7);

-- 1b. Customer 2 buys 5 x Paracetamol and 2 x Vitamin C (employee 1, cash)
CALL sp_process_sale(2, 1, 'Cash', ARRAY[3, 7], ARRAY[5, 2], NULL);

-- 1c. The new sale lines
SELECT * FROM vw_sales_details
 WHERE sale_id = (SELECT MAX(sale_id) FROM sales);

-- 1d. The invoice total (calculated by trigger 3)
SELECT sale_id, total_amount FROM sales
 WHERE sale_id = (SELECT MAX(sale_id) FROM sales);

-- 1e. Stock AFTER the sale (reduced by trigger 2)
SELECT medicine_id, medicine_name, stock_quantity
  FROM medicines WHERE medicine_id IN (3, 7);


-- ---------- TEST 2: Trigger 1 blocks a sale with INSUFFICIENT STOCK ----------
DO $$
DECLARE v_id INT;
BEGIN
    CALL sp_process_sale(1, 1, 'Cash', ARRAY[10], ARRAY[1000], v_id);
    RAISE NOTICE 'ERROR: sale should have been blocked!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'TEST 2 PASSED - blocked: %', SQLERRM;
END $$;


-- ---------- TEST 3: Trigger 1 blocks an EXPIRED medicine (Cough Syrup, id 12) ----------
DO $$
DECLARE v_id INT;
BEGIN
    CALL sp_process_sale(1, 1, 'Cash', ARRAY[12], ARRAY[1], v_id);
    RAISE NOTICE 'ERROR: sale should have been blocked!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'TEST 3 PASSED - blocked: %', SQLERRM;
END $$;


-- ---------- TEST 4: Triggers 4 and 5 (timestamp + price audit) ----------
-- 4a. BEFORE the price change
SELECT medicine_name, unit_price, updated_at FROM medicines WHERE medicine_id = 1;

-- 4b. Change the price of Amoxicillin
UPDATE medicines SET unit_price = 28.00 WHERE medicine_id = 1;

-- 4c. AFTER: new price and a new updated_at (trigger 4)
SELECT medicine_name, unit_price, updated_at FROM medicines WHERE medicine_id = 1;

-- 4d. The audit record (trigger 5)
SELECT * FROM price_audit_log;


-- ---------- TEST 5: Procedure sp_restock_medicine ----------
-- 5a. Stock BEFORE
SELECT medicine_id, medicine_name, stock_quantity, expiry_date
  FROM medicines WHERE medicine_id = 10;

-- 5b. Restock 100 units of Metformin with a new expiry date
CALL sp_restock_medicine(10, 100, '2028-12-31');

-- 5c. Stock AFTER
SELECT medicine_id, medicine_name, stock_quantity, expiry_date
  FROM medicines WHERE medicine_id = 10;

-- 5d. An invalid restock is rejected
DO $$
BEGIN
    CALL sp_restock_medicine(10, -5);
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'TEST 5d PASSED - blocked: %', SQLERRM;
END $$;


-- ---------- FINAL CHECK: stock report after all tests ----------
SELECT * FROM vw_current_stock_report ORDER BY stock_status, medicine_name;

-- ======================== END OF SCRIPT ========================






