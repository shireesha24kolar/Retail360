# Retail360 – Retail Sales & Business Performance Analytics

An end-to-end retail analytics project analyzing **revenue, profitability, customer segments, product performance, and regional KPIs** across 1,500 orders (2024–2025) using **Microsoft Excel, Power Query, MySQL, Power BI, and DAX**.

---

## Executive Summary (2024–2025)

| Metric | Value |
| :--- | :--- |
| **Total Orders** | `1,500` (deduplicated from `1,512` raw records) |
| **Total Revenue** | `$959,529.60` |
| **Total Profit** | `$344,823.60` |
| **Overall Profit Margin** | `35.94%` |
| **YoY Revenue Growth (2024 -> 2025)** | `+40.93%` (`$398,266.85` -> `$561,262.75`) |
| **Top Performing Region** | **West** (`$275,566.35` revenue \| `37.19%` margin) |
| **Highest Margin Segment** | **Home Office** (`38.60%` margin) |

---

## Tech Stack & Architecture

- **Microsoft Excel & Power Query (M)**: Data profiling, whitespace/casing normalization, mixed date parsing, and deduplication.
- **MySQL**: Star-schema database design (`fact_sales`, `dim_customers`, `dim_products`, `dim_date`) and analytical SQL using `JOIN`s, aggregations, CTEs, and window functions (`LAG`, `RANK`, `DENSE_RANK`, `NTILE`, rolling averages, Pareto 80/20).
- **Power BI & DAX**: Semantic Star Schema model, Time Intelligence measures (`SAMEPERIODLASTYEAR`, `TOTALYTD`, `DATESINPERIOD`), dynamic margin health status, and a 4-page interactive dashboard design.

```text
data/raw/*.csv  ──(Excel & Power Query M)──▶  data/cleaned/*.csv  ──▶  MySQL (Star Schema)  ──▶  Power BI & DAX
```

---

## Repository Structure

```text
Retail360/
├── data/
│   ├── raw/                        # Raw extracts with intentional data quality issues
│   └── cleaned/                    # Star-schema CSVs ready for MySQL & Power BI
├── excel_power_query/
│   ├── power_query_m_scripts.pq    # Power Query (M) cleaning & transformation scripts
│   └── data_cleaning_checklist.md  # Data profiling & Excel validation checklist
├── sql/
│   ├── 01_schema_and_load.sql      # MySQL DDL, foreign keys, indexes & LOAD DATA guide
│   ├── 02_kpi_and_revenue_analysis.sql
│   ├── 03_customer_segmentation.sql
│   └── 04_product_and_regional_perf.sql
├── power_bi/
│   ├── dax_measures.dax            # Complete DAX measures library
│   └── dashboard_design_spec.md    # 4-page Power BI layout, visuals & slicer spec
├── docs/
│   └── business_insights_and_recommendations.md
└── README.md
```

---

## Key Insights & Recommendations

1. **Discount Governance in Furniture**: Heavy `20%–30%` discounts in the **South** and **Central** regions compress Furniture margins to `32.64%` (pulling South's overall margin down to `33.88%`). Capping standard Furniture discounts at `15%` and bundling with Office Supplies (`52.65%` margin) can recover `2–3%` regional margin.
2. **Grow High-Margin Segments**: **Home Office** (`38.60%` margin) and **Corporate** (`36.32%` margin) outperform Consumer (`34.99%`) on profitability; targeted B2B retention campaigns can lift overall margin above `37%`.
3. **Q4 Inventory Readiness**: Order volume peaks in Q4 (Oct–Dec); pre-positioning top Technology and Furniture SKUs in West and East hubs protects fulfillment speed and conversion.

---

## How to Run Locally

1. **Clone the repository**:
   ```bash
   git clone https://github.com/siri-collab-arc/Retail360.git
   cd Retail360
   ```
2. **Inspect Data Cleaning**: Open `excel_power_query/power_query_m_scripts.pq` and `excel_power_query/data_cleaning_checklist.md` to review how `data/raw/` transforms into `data/cleaned/`.
3. **Load & Query in MySQL**:
   - Run `sql/01_schema_and_load.sql` in MySQL Workbench or CLI to create the `retail360` schema and load `data/cleaned/*.csv`.
   - Execute `sql/02_*.sql` through `sql/04_*.sql` to reproduce all KPIs, RFM segments, and Pareto analyses.
4. **Build in Power BI Desktop**:
   - Import `data/cleaned/*.csv`, configure the Star Schema relationships per `power_bi/dashboard_design_spec.md`, and paste measures from `power_bi/dax_measures.dax`.
