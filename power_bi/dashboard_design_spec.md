# Retail360 – Power BI Dashboard Design Specification

## 1. Data Model (Star Schema)

- **Fact Table**: `fact_sales` (1,500 order records, 2024–2025)
- **Dimension Tables**:
  - `dim_customers` (`customer_id` 1:* `fact_sales[customer_id]`)
  - `dim_products` (`product_id` 1:* `fact_sales[product_id]`)
  - `dim_date` (`date_key` 1:* `fact_sales[order_date]`, marked as Date Table)

---

## 2. Dashboard Pages & Visual Architecture

### Page 1: Executive Overview
- **Global Slicers**: Year (`2024`, `2025`), Region (`West`, `East`, `Central`, `South`), Segment (`Consumer`, `Corporate`, `Home Office`).
- **Top KPI Cards**:
  - `Total Revenue` (`$959.5K`) with `Revenue YoY %` (`+40.9%`)
  - `Total Profit` (`$344.8K`) with `Profit Margin %` (`35.94%`)
  - `Total Orders` (`1,500`) & `Average Order Value` (`$639.69`)
- **Visuals**:
  - *Line & Clustered Column Chart*: Monthly Revenue vs. Profit Margin % (`dim_date[year_month]`)
  - *Donut Chart*: Revenue Share by Customer Segment
  - *Clustered Bar Chart*: Revenue & Profit by Product Category

### Page 2: Regional & Fulfillment Performance
- **Visuals**:
  - *Filled Map / Matrix*: Revenue, Profit, Margin %, and Order Count by `Region` and `City`
  - *Scatter Plot*: `Avg Shipping Days` vs. `Profit Margin %` by Region
  - *KPI Table*: Regional leaderboard using `Regional Revenue Share %` and conditional formatting on `Margin Health Status`

### Page 3: Product & Discount Profitability
- **Visuals**:
  - *Top N Bar Chart*: Top 10 Products by Revenue (`Product Revenue Rank`)
  - *Ribbon / Matrix Visual*: Discount Tier (`0%`, `5-15%`, `20-30%`) vs. `Profit Margin %` across Categories
  - *Decomposition Tree*: `Total Profit` broken down by `Category -> Sub-Category -> Region`

### Page 4: Customer Segment Deep Dive
- **Visuals**:
  - *Clustered Column Chart*: `Revenue per Customer` & `Profit Margin %` by `Segment`
  - *Detail Table (Drill-through enabled)*: Customer ID, Name, Segment, Region, Orders, Total Revenue, Total Profit
