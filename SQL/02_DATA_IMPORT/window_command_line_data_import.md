# Olist E-Commerce Dataset: MySQL Command Line Import Guide

## Overview
The Olist E-Commerce dataset consists of 9 relational CSV files totaling over **1.5 million records**. Instead of using slow GUI import wizards, the raw CSV files are bulk-loaded directly via the **MySQL Command Line Client** using `LOAD DATA LOCAL INFILE` for speed and precision.

---

## Part 1: Command Line Setup & Connection

Follow these steps in the Windows Command Prompt (`cmd`) to enable local file imports and connect to the database:

### Step 1: Navigate to the MySQL `bin` Directory
```cmd
cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"
```

### Step 2: Enable `local_infile` Globally
1. Log into MySQL:
   ```cmd
   mysql -u root -p
   ```
2. Enter your password, enable local file loading on the server, and exit:
   ```sql
   SET GLOBAL local_infile = 1;
   quit;
   ```

### Step 3: Reconnect with Local File Permissions Enabled
1. Log back in with the `--local-infile=1` flag:
   ```cmd
   mysql --local-infile=1 -u root -p
   ```
2. Select your target database:
   ```sql
   USE olist_ecommerce;
   ```

---

## Part 2: SQL Data Import Scripts (`02_data_import.sql`)

Run the following `LOAD DATA LOCAL INFILE` scripts in order. Parent tables are loaded first to satisfy foreign key constraints, and `NULLIF()` is used to convert empty CSV strings into proper SQL `NULL` values.

```sql
-- ============================================================================
-- 1. PARENT TABLES (Load First)
-- ============================================================================

-- 1.1 Customers (99,441 rows)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 1.2 Geolocation (1,000,163 rows)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_geolocation_dataset.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 1.3 Sellers (3,095 rows)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 1.4 Product Category Translation (71 rows)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/product_category_name_translation.csv'
INTO TABLE product_category_translation
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 1.5 Products (32,951 rows - converts blank dimensions/categories to NULL)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, @cat, @name_len, @desc_len, @photos, @weight, @length, @height, @width)
SET 
  product_category_name = NULLIF(@cat, ''),
  product_name_length = NULLIF(@name_len, ''),
  product_description_length = NULLIF(@desc_len, ''),
  product_photos_qty = NULLIF(@photos, ''),
  product_weight_g = NULLIF(@weight, ''),
  product_length_cm = NULLIF(@length, ''),
  product_height_cm = NULLIF(@height, ''),
  product_width_cm = NULLIF(@width, '');

-- ============================================================================
-- 2. TRANSACTIONAL & CHILD TABLES (Load After Parent Tables)
-- ============================================================================

-- 2.1 Orders (99,441 rows - converts blank timestamps to NULL)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status, order_purchase_timestamp, @approved, @carrier, @customer, order_estimated_delivery_date)
SET 
  order_approved_at = NULLIF(@approved, ''),
  order_delivered_carrier_date = NULLIF(@carrier, ''),
  order_delivered_customer_date = NULLIF(@customer, '');

-- 2.2 Order Items (112,650 rows)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 2.3 Order Payments (103,886 rows)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 2.4 Order Reviews (98,409 rows - converts blank review titles/messages to NULL)
LOAD DATA LOCAL INFILE 'S:/SQL portfolio/archive/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(review_id, order_id, review_score, @title, @msg, review_creation_date, review_answer_timestamp)
SET 
  review_comment_title = NULLIF(@title, ''),
  review_comment_message = NULLIF(@msg, '');
```

---

## Part 3: Data Validation Query

Run this query after importing all files to verify that every table matches its expected record count:

```sql
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'product_category_translation', COUNT(*) FROM product_category_translation;
```

---

## Part 4: Essential CLI Navigation & Troubleshooting Commands

| Command / Shortcut | Purpose |
| :--- | :--- |
| `Ctrl + C` | Abort a running query or cancel a mistyped multi-line statement |
| `\c` | Clear the current input buffer without executing |
| `DESCRIBE table_name;` | Inspect column names, data types, and keys before importing |
| `SHOW WARNINGS LIMIT 10;` | View details if rows are skipped or truncated during `LOAD DATA` |
| `TRUNCATE TABLE table_name;` | Wipe all rows from a table before re-importing |
| `system cls;` | Clear the Windows Command Prompt screen |
