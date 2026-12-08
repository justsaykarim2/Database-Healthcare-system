LIMKOKWING UNIVERSITY OF CREATIVE TECHNOLOGY
Sierra Leone
Faculty of Information and Communication Technology
DCOMP 114 – DATABASE SYSTEMS
Assignment 2: Individual PostgreSQL Database Development Project
TECHNICAL REPORT
Pharmacy Management System
Student Name:ABDUL KARIM OBAMA JALLOH
Student ID:905006394


1. System Title
Pharmacy Management System: a PostgreSQL database for managing medicines, stock, suppliers, customers, employees and sales in a community pharmacy in Freetown, Sierra Leone.
2. System Overview
The Pharmacy Management System stores and manages the day-to-day activities of a pharmacy. It keeps a catalogue of medicines grouped into categories, records which supplier provides each medicine, tracks the quantity in stock and the expiry date, and records every sale made by an employee to a customer (or to a walk-in customer with no record).
The database contains 8 related tables, 3 views, 5 triggers and 2 stored procedures. Prices are in Leones (SLE). The sample data is based on medicines commonly sold in Sierra Leone, such as antimalarials, antibiotics and analgesics.
3. Problem Being Addressed
Pharmacies that rely on paper records or spreadsheets commonly face the following problems:
•Wrong stock levels: stock is updated by hand after each sale, so the figures drift away from reality.
•Unsafe sales: expired medicines or medicines that are out of stock can be sold by mistake.
•Calculation errors: invoice totals are added up manually and can be wrong.
•No accountability: price changes are not recorded, so nobody can see who changed a price and when.
•Slow reporting: managers cannot quickly see what must be reordered, who the best customers are or which medicines never sell.
This database solves these problems by enforcing rules inside the database itself (constraints, triggers and procedures) and by providing ready-made reports (views and JOIN queries).
4. Database Structure
4.1 Tables
Table	Purpose	Primary key / Foreign keys
categories	Groups of medicines (Antibiotics, Analgesics, etc.)	PK category_id
suppliers	Companies that deliver medicines	PK supplier_id
medicines	Medicines with price, stock, reorder level and expiry date	PK medicine_id; FK category_id, supplier_id
customers	Registered customers	PK customer_id
employees	Pharmacy staff who make sales	PK employee_id
sales	One row per invoice (date, payment method, total)	PK sale_id; FK customer_id (optional), employee_id
sale_items	The medicines and quantities on each invoice	PK sale_item_id; FK sale_id, medicine_id
price_audit_log	History of medicine price changes	PK audit_id; FK medicine_id

4.2 Relationships
•One category has many medicines, and one supplier supplies many medicines (one-to-many).
•One employee and (optionally) one customer are linked to many sales. A sale with no customer is a walk-in sale.
•One sale has many sale_items, and one medicine can appear in many sale_items. Together sales and sale_items link customers, employees and medicines (many-to-many between sales and medicines, resolved by sale_items).
•One medicine has many price_audit_log records.
4.3 Constraints Used
•PRIMARY KEY and FOREIGN KEY on every table, so no record can point to something that does not exist.
•NOT NULL on essential columns such as names, prices and dates.
•UNIQUE on category name, supplier name, medicine name, phone numbers and on (sale_id, medicine_id) so the same medicine cannot be listed twice on one invoice.
•CHECK rules: unit_price > 0, stock_quantity >= 0, quantity > 0, employee role limited to Pharmacist / Cashier / Store Keeper / Manager, payment method limited to Cash / Card / Mobile Money.
•DEFAULT and GENERATED columns: created_at and updated_at default to the current time, and sale_items.line_total is calculated automatically as quantity × unit_price.
4.4 Sample Data
Realistic data was loaded into all tables. Some records were included on purpose to make the JOINs meaningful: a category with no medicines (Dermatology), a supplier that supplies nothing yet (Bo Pharma Wholesale), a customer who has not bought anything (Sorie Mansaray), a walk-in sale, an expired medicine (Cough Syrup) and a low-stock medicine (Metformin).
Table	Rows loaded
categories	8
suppliers	4
medicines	12
customers	6
employees	4
sales	8
sale_items	17
5. Major PostgreSQL Features Used
5.1 Advanced Queries and JOINs
Eight queries were written, each answering a useful business question.
Query	Type	Question answered
Q1	CTE + window function (LAG)	What is the monthly revenue, and how did it change from the previous month?
Q2	Correlated subquery	Which medicines cost more than the average price of their category?
Q3	INNER JOIN (+ LEFT JOIN)	Full invoice detail: who sold what to whom (4 tables joined)
Q4	LEFT JOIN	Which medicines have never been sold?
Q5	LEFT JOIN	How much has each customer spent, including customers with no purchases?
Q6	RIGHT JOIN	How many medicines and units are in each category, including empty categories?
Q7	RIGHT JOIN	How many medicines does each supplier provide, including suppliers with none?
Q8	INNER JOIN + GROUP BY	How much revenue did each employee generate?

5.2 Views
View	Purpose
vw_current_stock_report	Shows every medicine with its category, supplier and a stock status (OK, LOW STOCK, OUT OF STOCK or EXPIRED) so the pharmacist knows what to reorder or remove.
vw_customer_purchase_summary	Shows each customer's number of purchases, total spent and last purchase date (LEFT JOIN, so inactive customers still appear).
vw_sales_details	A ready-made report of every invoice line (date, customer, employee, medicine, quantity, amount), hiding a four-table join.

5.3 Triggers
Each trigger is commented in the SQL script with the event that activates it, when it runs, what it does and why it is needed.
Trigger	Event / Timing	What it does and why
trg_validate_sale_item	INSERT on sale_items / BEFORE	Blocks a sale line if the medicine is expired or stock is not enough, and copies the current price if none is given. Prevents unsafe or impossible sales.
trg_reduce_stock	INSERT on sale_items / AFTER	Subtracts the quantity sold from stock automatically, so stock is always accurate.
trg_update_sale_total	INSERT, UPDATE, DELETE on sale_items / AFTER	Recalculates the invoice total from its lines, so totals never have manual errors.
trg_medicines_updated_at	UPDATE on medicines / BEFORE	Sets updated_at to the current time, showing when a record last changed.
trg_audit_price_change	UPDATE of unit_price on medicines / AFTER	Saves the old price, new price, user and time in price_audit_log, giving managers an audit trail.

5.4 Stored Procedures
•sp_process_sale: processes a complete sale in one call. It validates the employee, customer and the medicine and quantity lists, creates the invoice, and adds each medicine. The triggers then check stock and expiry, reduce stock and calculate the total. If any medicine fails, the whole sale is rolled back, so there are no half-finished sales.
•sp_restock_medicine: adds delivered stock to a medicine and optionally updates its expiry date. It rejects zero or negative quantities and unknown medicines.
CALL sp_process_sale(2, 1, 'Cash', ARRAY[3, 7], ARRAY[5, 2], NULL);
CALL sp_restock_medicine(10, 100, '2028-12-31');
6. Testing Evidence
The complete script was run on PostgreSQL (pgAdmin 4) on an empty database. The results below were produced by the script and match the data loaded.
6.1 JOIN Query Results
Q4 (LEFT JOIN): medicines never sold
medicine_name	stock_quantity	expiry_date
Cough Syrup 100ml	15	2026-06-30
Oral Rehydration Salts	400	2028-04-30
Q5 (LEFT JOIN): total spent per customer
full_name	number_of_purchases	total_spent
Kadiatu Koroma	2	211.00
Abdul Jalloh	2	155.00
Hawa Sankoh	1	150.00
Alhaji Kamara	1	135.00
Mariama Turay	1	74.00
Sorie Mansaray	0	0.00
Sorie Mansaray appears with 0 purchases only because a LEFT JOIN keeps customers without sales.
Q6 (RIGHT JOIN): medicines and stock per category
category_name	number_of_medicines	total_units_in_stock
Vitamins & Supplements	3	824
Analgesics	2	771
Antibiotics	2	315
Antimalarials	2	178
Antidiabetics	1	17
Antihypertensives	1	89
Cold & Cough	1	15
Dermatology	0	0
Dermatology appears with 0 medicines only because a RIGHT JOIN keeps every category.
6.2 Views: Created, Run and Explained
vw_current_stock_report (SELECT * FROM vw_current_stock_report ORDER BY stock_status, medicine_name)
medicine_name	stock	reorder_level	expiry_date	stock_status
Cough Syrup 100ml	15	20	2026-06-30	EXPIRED
Metformin 500mg Tablets	17	40	2027-10-31	LOW STOCK
Amlodipine 5mg Tablets	89	40	2028-02-29	OK
Amoxicillin 500mg Capsules	197	50	2028-03-31	OK
Artesunate Injection 60mg	31	30	2027-09-30	OK
Ciprofloxacin 500mg Tablets	118	40	2027-11-30	OK
Coartem (Artemether/Lumefantrine)	147	60	2028-01-31	OK
Ibuprofen 400mg Tablets	291	80	2027-12-31	OK
Multivitamin Tablets	177	50	2028-05-31	OK
Oral Rehydration Salts	400	100	2028-04-30	OK
Paracetamol 500mg Tablets	480	100	2028-06-30	OK
Vitamin C 1000mg	247	50	2028-09-30	OK
Purpose: it turns raw stock numbers into a clear status. The expired Cough Syrup and the low-stock Metformin are flagged immediately for action.
vw_customer_purchase_summary
full_name	total_purchases	total_spent	last_purchase_date
Kadiatu Koroma	2	211.00	2026-11-02
Abdul Jalloh	2	155.00	2026-11-19
Hawa Sankoh	1	150.00	2026-11-15
Alhaji Kamara	1	135.00	2026-11-08
Mariama Turay	1	74.00	2026-10-12
Sorie Mansaray	0	0.00	(none)
Purpose: it summarises customer activity for loyalty offers and shows customers who have never purchased.
vw_sales_details (17 rows returned; first 6 shown)
sale_id	customer	employee	medicine	qty	line_total
1	Kadiatu Koroma	Aminata Kamara	Paracetamol 500mg Tablets	10	50.00
1	Kadiatu Koroma	Aminata Kamara	Vitamin C 1000mg	2	24.00
2	Abdul Jalloh	Mohamed Sesay	Coartem (Artemether/Lumefantrine)	2	90.00
2	Abdul Jalloh	Mohamed Sesay	Paracetamol 500mg Tablets	6	30.00
3	Mariama Turay	Aminata Kamara	Amlodipine 5mg Tablets	1	20.00
3	Mariama Turay	Aminata Kamara	Metformin 500mg Tablets	3	54.00
Purpose: a single ready-made report of all invoice lines, so managers do not need to rewrite a four-table join.
6.3 Stored Procedure Tests
Test 1: sp_process_sale (successful sale)
Customer 2 (Abdul Jalloh) bought 5 × Paracetamol and 2 × Vitamin C, served by employee 1, paid in cash.
Check	Before	After	Result
Paracetamol stock	480	475	Stock reduced by trigger 2
Vitamin C stock	247	245	Stock reduced by trigger 2
New invoice total	-	49.00	(5 × 5.00) + (2 × 12.00), set by trigger 3
Message returned	-	Sale 9 processed successfully. Total = 49.00 SLE	Procedure completed

Test 5: sp_restock_medicine
Check	Before	After
Metformin stock	17	117
Metformin expiry date	2027-10-31	2028-12-31
CALL sp_restock_medicine(10, -5)	-	Rejected: Restock quantity must be greater than zero
6.4 Trigger Tests
Test	Action	Expected and actual result
Test 2: trigger 1	Sale of 1000 units of Metformin (17 in stock)	Blocked: only 17 unit(s) of Metformin 500mg Tablets in stock, 1000 requested. Whole sale rolled back.
Test 3: trigger 1	Sale of expired Cough Syrup	Blocked: Cough Syrup 100ml expired on 2026-06-30. Whole sale rolled back.
Test 1: triggers 2 and 3	Normal sale through sp_process_sale	Stock reduced and invoice total calculated automatically (see 6.3).
Test 4: trigger 4	UPDATE unit_price of Amoxicillin to 28.00	updated_at changed to the current date and time.
Test 4: trigger 5	Same update	price_audit_log received one row: medicine 1, old_price 25.00, new_price 28.00, with user and time.

After the tests, the stock report shows only one problem item (the expired Cough Syrup), because Metformin was restocked to 117 units.
7. Conclusion
This project delivered a working PostgreSQL database for a pharmacy, with 8 related tables, realistic sample data, eight queries using INNER, LEFT and RIGHT JOINs, three views, five triggers and two stored procedures. All required features were tested and produced the expected results.
The main benefit is that important business rules are enforced by the database itself. Expired or out-of-stock medicines cannot be sold, stock and invoice totals update automatically, and every price change is recorded. The views and queries give the pharmacy quick answers about stock, customers and sales.
Possible future improvements include purchase orders from suppliers, prescription records, restoring stock when a sale line is deleted, and user roles with different access rights.
The complete implementation is in the submitted SQL file, which is organised into tables, triggers, sample data, queries, JOINs, views, procedures and tests.
