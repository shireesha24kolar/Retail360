# Excel & Power Query Data Cleaning Checklist

This document outlines the data profiling, cleaning, and transformation workflow applied to the raw retail extracts (`data/raw/`) before loading into the analytical Star Schema (`data/cleaned/`) and MySQL.

## 1. Data Quality Issues Identified in Raw Extracts

| Table | Issue Found | Impact | Resolution |
| :--- | :--- | :--- | :--- |
| `retail_sales_raw.csv` | **12 duplicate `order_id` rows** (1,512 raw vs. 1,500 unique) | Inflates revenue and order counts | `Table.Distinct(..., {"order_id"})` |
| `retail_sales_raw.csv` | **Mixed date formats** (`yyyy-MM-dd` and `MM/dd/yyyy`) | Date parsing errors in SQL/Power BI | Standardized via `Date.FromText(_, "en-US")` |
| `retail_sales_raw.csv` | **Leading/trailing whitespace** in `ship_mode` | Splits categories in slicers/GROUP BY | `Text.Trim` applied |
| `customers_raw.csv` | **Whitespace & lowercase** in `customer_name` and `segment` | Broken segment aggregations | `Text.Trim` + `Text.Proper` |
| `products_raw.csv` | **Leading/trailing spaces** in `category` | Duplicate category buckets | `Text.Trim` applied |

## 2. Excel Pre-Ingestion Validation Checks

1. **Duplicate Detection**: Conditional Formatting (`Highlight Cells Rules -> Duplicate Values`) on `order_id` to confirm 12 duplicate entries.
2. **Numeric Range Checks**: Verified `quantity >= 1`, `discount_rate` between `0.00` and `0.30`, and `sales_amount = ROUND(quantity * unit_price * (1 - discount_rate), 2)`.
3. **Referential Integrity**: Used `XLOOKUP` to verify 100% of `customer_id` and `product_id` values in `fact_sales` match `dim_customers` and `dim_products`.
4. **PivotTable Sanity Check**: Built an Excel PivotTable by `Region` and `Category` to reconcile total revenue (`$959,529.60`) and total profit (`$344,823.60`) prior to MySQL and Power BI ingestion.
