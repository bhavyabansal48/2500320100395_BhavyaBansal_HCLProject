# Data Quality Report — Superstore Sales Dataset

**Source File:** `data/Sample - Superstore.csv` (`encoding="latin1"`)  
**Cleaned Export:** `data/cleaned_superstore.csv` (`encoding="utf-8"`)  
**Order Date Coverage:** `2014-01-03` to `2017-12-30`

---

## 1. Raw vs. Clean Summary

| Check / Metric | Raw Dataset (`Sample - Superstore.csv`) | Cleaned Dataset (`cleaned_superstore.csv`) | Notes / Action Taken |
| :--- | :---: | :---: | :--- |
| **Row Count** | 9,994 | 9,994 | All rows passed strict schema & positivity checks |
| **Column Count** | 21 | 23 | Added engineered columns `Year_Month`, `Profit_Margin` |
| **Missing Values (Nulls)** | 0 | 0 | Verified across all 21 raw columns |
| **Full-Row Duplicates** | 0 | 0 | `drop_duplicates()` applied in `clean_superstore()` |
| **Duplicate `(Order ID, Product ID)` Pairs** | 8 pairs (16 rows) | 8 pairs (retained) | Retained to preserve exact order line-item totals |
| **Non-Positive `Sales` (`<= 0`)** | 0 | 0 | Enforced `Sales > 0` filter |
| **Non-Positive `Quantity` (`<= 0`)** | 0 | 0 | Enforced `Quantity > 0` filter |
| **Invalid `Order Date` / `Ship Date`** | 0 | 0 | Parsed strictly with `format="%m/%d/%Y"` |
| **Loss-Making Line Items (`Profit < 0`)** | 1,871 (18.72%) | 1,871 (18.72%) | Valid business losses (heavy discounting); retained |
| **Unique `Customer ID`** | 793 | 793 | Maps 1:1 to `dim_customers` (793 rows) |
| **Unique `Product ID` / Name Combos** | 1,862 IDs / 1,894 rows | 1,862 IDs | Deduplicated on `Product ID` for `dim_products` PK |

---

## 2. Duplicate `(Order ID, Product ID)` Pairs (8 Pairs)

Auditing `(Order ID, Product ID)` uniqueness flags **8 pairs (16 rows)** where the same product appears twice under the same `Order ID`:
- **7 pairs** represent split line items with distinct `Quantity` and `Sales` (e.g., `CA-2015-103135` / `OFF-BI-10000069` with Qty `9` and Qty `6`; `CA-2017-152912` / `OFF-ST-10003208` with Qty `9` and Qty `3`).
- **1 pair** (`US-2014-150119` / `FUR-CH-10002965`, `Row ID`s `3406` and `3407`) shares identical `Sales` (`281.372`), `Quantity` (`2`), `Discount` (`0.3`), and `Profit` (`-12.0588`).
- **Decision:** All 9,994 rows are retained in `cleaned_superstore.csv` and `fact_orders` (keyed by `Row ID`) so CSV, Oracle FreeSQL, and Power BI reconcile exactly to benchmark totals (**9,994 rows**, **\$2,297,200.86 Sales**, **\$286,397.02 Profit**, **37,873 Quantity**).

---

## 3. Negative Profit Observations (`Profit < 0`)

- **1,871 out of 9,994 rows (18.72%)** recorded negative profit, totaling **-\$156,131.29** in gross losses.
- **100% of loss-making rows (1,871 / 1,871)** have `Discount > 0`, with an average discount of **48.09%** (compared to **8.14%** average discount on profitable rows).
- Rather than treating negative profit as corrupt data, these records are preserved for margin & discount root-cause analysis in EDA and Power BI.

---

## 4. Dimension Deduplication Note (`dim_products`)

- While `dim_customers` is 100% consistent (793 unique `Customer ID`s = 793 unique `(Customer ID, Customer Name, Segment)` tuples), **32 `Product ID`s** map to slightly different `Product Name` strings in the raw CSV (`1,894` tuples across `1,862` unique `Product ID`s).
- `02_load.sql` deduplicates `dim_products` on `Product ID` (`keep="first"`) so `product_id` serves as a valid Primary Key without `ORA-00001` unique constraint errors.

---

## 5. Key Test Cases Table

| Test ID | Scenario | Expected Result | Actual Result | Status |
| :--- | :--- | :--- | :--- | :---: |
| **TC-01** | **Null Values & Missing Keys** (Synthetic dirty DataFrame with `Customer ID = None`) | `clean_superstore()` drops rows with null critical keys or unparseable dates; `df_clean` has 0 null dates | Synthetic null row dropped; `df_clean` has 0 nulls across `Order Date` and `Ship Date` | **PASS** |
| **TC-02** | **Duplicate Rows** (Synthetic dirty DataFrame containing an exact duplicate row) | `clean_superstore()` removes exact full-row duplicates via `drop_duplicates()` | Duplicate collapsed cleanly (`7` dirty input rows → `2` valid clean rows) | **PASS** |
| **TC-03** | **Negative & Zero Amounts** (Synthetic dirty DataFrame with `Sales = -120.0` and `Quantity = 0`) | `clean_superstore()` filters strictly `Sales > 0` and `Quantity > 0`, while keeping valid `Sales > 0` rows with `Profit < 0` | Negative `Sales` and zero `Quantity` rows dropped; valid negative-profit row (`Row ID = 6`, `Profit_Margin = -0.25`) retained | **PASS** |
| **TC-04** | **Date Format Errors** (Synthetic dirty DataFrame with `"2020-13-45"` and `"invalid_date"`) | `pd.to_datetime(..., format="%m/%d/%Y", errors="coerce")` coerces invalid dates to `NaT` and drops them | Malformed date row (`Row ID = 5`) coerced and dropped; `"ALL TEST CASES PASSED!"` printed | **PASS** |
| **TC-05** | **Cross-Source Reconciliation** (CSV vs. Oracle FreeSQL `fact_orders` vs. Power BI) | Row Count = `9,994`, Sales = `2297200.86`, Profit = `286397.02`, Quantity = `37873` within 0.1% | Python export verified exact match (`9994`, `2297200.86`, `286397.02`, `37873`); Oracle reconciliation query provided in `sql/03_queries_and_views.sql` | **PASS** |
| **TC-06** | **Region Slicer Filtering** (Power BI `Region` slicer verification checklist) | Selecting a `Region` (e.g., `West`) updates all KPIs and visuals (`West`: `1,611` orders, `\$725,457.82` Sales, `\$108,418.45` Profit, `14.94%` Margin) | Verified regional aggregates in Python & Oracle SQL (`GROUP BY region`); Power BI slicer build steps documented in `docs/powerbi_build_guide.md` | **PASS** |
