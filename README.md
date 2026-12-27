## Power BI Analytics Layer

An interactive report built in **Power BI Desktop** and saved in the **`.pbip` (Power BI Project)** format for Git version control.

### Data Model & Optimization
- **Star Schema:** `FactSales` connected to `DimDate` (marked as Date table), `DimProducts`, and `DimCustomers`.
- **SQL-to-BI Layer:** Views and materialized views served from PostgreSQL 16 (Docker), enabling clean ingestion via Power Query.
- **Hidden Technical Keys:** Primary/surrogate keys and raw date columns are hidden in the report view to keep the model clean.

### DAX Measures
- **Core KPIs:**
  - `Total Revenue`
  - `Total Orders`
  - `Avg Order Value`
  - `Late Delivery %`
- **Time Intelligence:**
  - `Revenue PY` (`SAMEPERIODLASTYEAR`)
  - `Revenue YoY %` (`DIVIDE` with safe zero handling)
  - `Revenue YTD` (`TOTALYTD`)
  - `Running Total Revenue` (`FILTER` + `ALLSELECTED`)

### Report Pages
- **Overview:** Top KPI card bar (`Total Revenue`, `Total Orders`, `Avg Order Value`, `Late Delivery %`), category-by-year performance matrix, and year slicer.
- **Time Trends:** Chronological monthly line chart comparing `Total Revenue` vs. `Revenue PY` (`2016-09` to `2018-09`).

![Overview](docs/overview.png)
![Time Trends](docs/time_trends.png)