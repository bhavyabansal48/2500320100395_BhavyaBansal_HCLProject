# Project No. 1: Sales Performance Dashboard (Retail & E-Commerce)

**HCL Data Analyst Project** | End-to-End Analytics Pipeline using **Python (Pandas/Matplotlib)**, **Oracle FreeSQL (Star Schema)**, and **Power BI Desktop**

---

## 1. Problem Statement
Retail & e-commerce leadership needs visibility into revenue growth, profit margin leakage, regional performance, and product-level profitability across `2014–2017` Superstore transactions (`9,994` line items across `5,009` orders). Specifically, this project:
1. Audits and cleans raw transactional CSV data with automated unit tests.
2. Models a normalized 3-table **Star Schema** in **Oracle FreeSQL** (`dim_customers`, `dim_products`, `fact_orders`) with analytical SQL queries and a reporting view.
3. Provides a **Power BI Desktop** dashboard specification with interactive slicers (`Region`, `Category`, `Segment`, `Year`), drill-down hierarchies, and strict cross-source numerical reconciliation (`<= 0.1%` variance).

---

## 2. Core KPI Definitions & Benchmark Totals

| KPI | Definition / Formula | Benchmark Value |
| :--- | :--- | :---: |
| **Row Count** | Total cleaned order line items (`COUNT(*)`) | **9,994** |
| **Total Orders** | Distinct order count (`COUNT(DISTINCT order_id)` / `DISTINCTCOUNT`) | **5,009** |
| **Total Sales** | Sum of line-item revenue (`SUM(sales)`) | **\$2,297,200.86** |
| **Total Profit** | Sum of net profit (`SUM(profit)`) | **\$286,397.02** |
| **Profit Margin %** | `Total Profit / Total Sales` | **12.47%** |
| **Total Quantity** | Sum of units sold (`SUM(quantity)`) | **37,873** |

---

## 3. Star Schema Overview

![Superstore Star Schema](docs/star_schema.png)

- **`fact_orders` (9,994 rows):** Grain = order line item (`row_id` PK), containing dates (`order_date`, `ship_date`), shipping mode, geography (`region`, `state`, `city`), foreign keys (`customer_id`, `product_id`), and measures (`sales`, `quantity`, `discount`, `profit`).
- **`dim_customers` (793 rows):** `customer_id` (PK), `customer_name`, `segment`.
- **`dim_products` (1,862 rows):** `product_id` (PK, deduplicated on `Product ID`), `product_name`, `category`, `sub_category`.

---

## 4. Folder Structure

```text
HCL_project/
├── .gitignore
├── README.md
├── data/
│   ├── Sample - Superstore.csv          # Raw dataset (9,994 rows, 21 columns)
│   └── cleaned_superstore.csv           # Cleaned & feature-engineered CSV (9,994 rows, 23 columns)
├── notebooks/
│   └── 01_data_cleaning_and_eda.ipynb   # Data audit, clean_superstore(), unit tests, EDA, SQL/diagram export
├── sql/
│   ├── 01_ddl.sql                       # Oracle Star Schema DDL (dim_customers, dim_products, fact_orders)
│   ├── 02_load.sql                      # 12,649 INSERT statements + COMMIT;
│   └── 03_queries_and_views.sql         # Reconciliation, KPI breakdowns, Top 10 RANK, cumulative trend, view
├── powerbi/
│   └── README.md                        # Placeholder for your Power BI Desktop (.pbix) file
└── docs/
    ├── star_schema.png                  # Star schema ER diagram
    ├── data_quality_report.md           # Audit findings, duplicate analysis, Key Test Cases Table
    ├── insights_summary.md              # 7 data-backed business insights
    ├── powerbi_build_guide.md           # Step-by-step Power BI DAX, slicers & drill-down guide
    └── demo_video_script.md             # 2-minute walkthrough script
```

---

## 5. How to Run

### A. Python / Jupyter Notebook
1. Ensure Python 3.10+ with `pandas`, `numpy`, and `matplotlib` is installed.
2. Open and run all cells in [`notebooks/01_data_cleaning_and_eda.ipynb`](notebooks/01_data_cleaning_and_eda.ipynb).
3. Verify `"ALL TEST CASES PASSED!"` and exact reconciliation totals (`9994` rows, `2297200.86` sales, `286397.02` profit, `37873` quantity). Running the notebook regenerates `data/cleaned_superstore.csv`, `sql/01_ddl.sql`, `sql/02_load.sql`, and `docs/star_schema.png`.

### B. Oracle FreeSQL
1. Log in to **Oracle FreeSQL** (or SQL Developer / SQLcl).
2. Run [`sql/01_ddl.sql`](sql/01_ddl.sql) to create `dim_customers`, `dim_products`, and `fact_orders`.
3. Run [`sql/02_load.sql`](sql/02_load.sql) to load all `793` customers, `1,862` products, and `9,994` fact rows and commit.
4. Run [`sql/03_queries_and_views.sql`](sql/03_queries_and_views.sql) to verify reconciliation totals, run the 5 analytical queries, and create `vw_regional_category_summary`.

### C. Power BI Desktop
1. Follow [`docs/powerbi_build_guide.md`](docs/powerbi_build_guide.md) to load `data/cleaned_superstore.csv`.
2. Add the DAX measures, `Region` / `Category` / `Segment` / `Year` slicers, and drill-down visuals.
3. Confirm unfiltered KPI cards match Python & Oracle within `0.1%`, then save the `.pbix` file in `powerbi/`.
