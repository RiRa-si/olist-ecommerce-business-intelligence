# Olist E-Commerce Business Analysis

## Project Overview

This project focuses on analyzing the Brazilian Olist E-Commerce dataset using **MySQL**. The goal is to explore business performance, identify trends, evaluate customer and seller activity, and analyze sales, payments, and delivery performance.

The project covers data quality validation, business analysis, and advanced SQL analysis.

## Tools Used

- MySQL
- MySQL Workbench
- SQL

## Dataset

**Brazilian E-Commerce Public Dataset by Olist**

The dataset contains e-commerce information, including customers, orders, products, sellers, payments, reviews, and order items.

## Project Structure

```text
OLIST_ECOMMERCE_PROJECT/
│
├── 01_SQL/
│   ├── 01_DATABASE_SETUP/
│   ├── 02_DATA_IMPORT/
│   ├── 03_DATA_QUALITY/
│   │   ├── 01_DATA_QUALITY_AND_VALIDATION.SQL
│   │   └── 02_ORDER_REVIEWS_DUPLICATE_INVESTIGATION.SQL
│   ├── 04_BUSINESS_ANALYSIS/
│   │   └── 01_BUSINESS_ANALYSIS.SQL
│   └── 05_ADVANCED_ANALYSIS/
│       └── 01_ADVANCED_SQL_ANALYSIS.SQL
│
├── 02_POWER_BI/
├── 03_DOCUMENTATION/
└── README.md
```

## Project Phases

### 1. Data Quality and Validation

- Checked missing values and duplicate records.
- Investigated duplicate review IDs.
- Validated customer, order, product, and seller relationships.
- Checked invalid prices, freight values, payment values, and review scores.
- Analyzed delivery date inconsistencies.

### 2. Business Analysis

Performed analysis across six areas:

- Order Analysis
- Sales and Revenue Analysis
- Product Analysis
- Customer Analysis
- Seller Analysis
- Delivery, Payment, and Review Analysis

### 3. Advanced SQL Analysis

Applied advanced SQL concepts to solve business problems, including:

- Month-over-Month Revenue Growth
- Year-over-Year Revenue Growth
- Top Products by Category
- Top Customers by State
- Customer Purchase Frequency
- Customer Segmentation
- Repeat vs One-Time Customers
- Seller Revenue Ranking
- Running Monthly Revenue
- Revenue Contribution Percentage
- Moving Average of Monthly Revenue
- Order Value Classification
- Payment Behavior Analysis
- Delivery Performance Ranking
- Comprehensive Business Performance Report

## Key Business Findings

| Metric | Result |
|---|---:|
| Total Orders | 99,441 |
| Total Revenue | 13,591,643.70 |
| Average Order Value | 137.75 |
| Unique Customers | 96,096 |
| Total Sellers | 3,095 |
| Average Delivery Time | 12.50 days |
| Late Delivery Percentage | 8.11% |

### Additional Findings

- One-time customers accounted for approximately 96.88% of customers.
- Repeat customers accounted for approximately 3.12%.
- Credit card was the most frequently used payment method.
- The highest revenue contribution among product categories came from `beleza_saude`.
- The analysis identified 7,827 late deliveries.

*Note: Revenue and AOV are calculated using order-item prices and exclude freight charges. Delivery metrics use the applicable delivered orders with available delivery dates.*

## SQL Concepts Practiced

- SELECT, WHERE, ORDER BY
- GROUP BY and HAVING
- Aggregate Functions
- Joins
- Subqueries
- Common Table Expressions (CTEs)
- CASE Statements
- Window Functions
- RANK and DENSE_RANK
- LAG
- Running Totals
- Moving Averages
- Date and Time Functions

## Future Work

- Develop an interactive Power BI dashboard.
- Add dashboard screenshots and further documentation.
- Present business insights through visualizations.

## Author

**Ritesh Raj**

[GitHub](https://github.com/RiRa-si)  
[LinkedIn](https://www.linkedin.com/in/ritesh-raj-6259b9328/)
