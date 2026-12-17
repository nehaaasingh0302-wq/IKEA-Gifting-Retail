# IKEA Retail RFM Customer Segmentation & Churn Analytics

End-to-end retail customer analytics pipeline combining **PostgreSQL** data integration and deduplication, **Python** RFM (Recency, Frequency, Monetary) scoring and churn modeling, and a **2-page interactive Microsoft Power BI** executive dashboard.

---

## Executive Summary

Using **1,033,036 cleaned retail transaction rows** spanning **25 months (December 2009 – December 2011)** across **5,881 unique customers**, this project segments customers by purchasing behavior, measures 180-day churn risk, and highlights revenue concentration across segments.

| Metric | Value |
| :--- | :--- |
| Cleaned Transactions Analyzed | **1,033,036 rows** |
| Unique Customers | **5,881** |
| Time Span | **25 Months** (Dec 2009 – Dec 2011) |
| Total Customer RFM Revenue | **17,374,804.25** |
| Active vs. Churned Customers (>180 days) | **3,481 Active (59.19%)** / **2,400 Churned (40.81%)** |
| Top Revenue Segment (`Champions`) | **68.09% of total revenue** from **21.92% of customers** |

---

## Tech Stack

- **Database & SQL:** PostgreSQL (`UNION ALL`, `TO_TIMESTAMP`, `CAST`, `ROW_NUMBER() OVER (... ORDER BY ctid)`, data quality audit queries)
- **Data Processing & Analysis:** Python (`Pandas`, `Matplotlib`, `Seaborn`), Jupyter Notebook
- **Business Intelligence:** Microsoft Power BI (`DAX` measures, multi-page navigation with Bookmarks, KPI cards, dynamic slicers)

---

## Project Pipeline

### 1. SQL Data Integration & Deduplication (`EcommerceCustomerAnalytics.sql`)
- Ingested two multi-year retail transaction tables (`year_2009_2010` and `year_2010_2011`) into PostgreSQL and combined them via `UNION ALL` into `RetailCombined`.
- Parsed string timestamps with `TO_TIMESTAMP(InvoiceDate, 'DD/MM/YYYY HH24:MI')` and cast `Price` to `NUMERIC(10,2)`.
- Audited missing `Customer_ID`, `Quantity <= 0`, missing `Description`, and exact duplicate records.
- Deduplicated records using a CTE with `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ctid)` to create the `RetailCleaned` table.

### 2. Python RFM & Churn Modeling (`ikea_rfm_churn_analysis.ipynb`)
- Standardized schemas, converted `InvoiceDate` to UTC timestamps, filtered valid purchases (`Customer_ID` present, `Quantity > 0`), and computed line-item `Revenue = Quantity * Price` and `InvoiceMonth`.
- Calculated customer-level **Recency**, **Frequency** (unique invoices), and **Monetary** (total spend) metrics against snapshot date `2011-12-10`.
- Applied quintile binning (`pd.qcut` with scores `1–5`) and rule-based segmentation to classify customers into **7 behavioral segments**.
- Created a binary churn flag (`IsChurned = 'Yes'` when `Recency > 180` days), verified zero unmapped customer segments, and exported `EcommerceDashboard_Final.csv` for Power BI.

### 3. Power BI Executive Dashboard (`IKEA Dashboard.pbix`)
- **2-Page Report** with **Customer** and **Revenue** bookmark views.
- **Executive KPIs:** Total Revenue, Total Customers, Churn Rate, and Avg Customer Value.
- **Visuals:** YoY, QoQ, and MoM revenue and customer trends; Total Revenue & Customers by Segment; Customer & Revenue Retention by Segment (`IsChurned`).
- **Interactive Slicers:** Segment, Country, Year, Quarter, Month, and Churn Status (`IsChurned`).

---

## Key Findings: RFM Customer Segments

| Segment | Customer Count | Customer Share | Total Revenue | Revenue Share |
| :--- | :---: | :---: | :---: | :---: |
| **Champions** | 1,289 | 21.92% | 11,830,781.14 | 68.09% |
| **Loyal Customers** | 709 | 12.06% | 1,885,158.36 | 10.85% |
| **At Risk** | 615 | 10.46% | 1,504,276.33 | 8.66% |
| **Potential Loyalists** | 896 | 15.24% | 940,272.84 | 5.41% |
| **Hibernating** | 1,529 | 26.00% | 655,951.48 | 3.78% |
| **Recent Customers** | 442 | 7.52% | 392,021.57 | 2.26% |
| **Others** | 401 | 6.82% | 166,342.53 | 0.96% |

### Actionable Takeaways
1. **Protect High-Value Revenue:** Nearly **68.1%** of total revenue comes from **Champions** (21.9% of customers). Retaining this tier via VIP loyalty perks and early product access directly safeguards top-line revenue.
2. **Win-Back Campaigns for `At Risk` Customers:** **615 At Risk customers** represent **1.50M** in historical spend (`8.66%` of total revenue). Targeted reactivation offers before crossing the 180-day churn threshold offer the highest ROI.
3. **Convert `Potential Loyalists`:** With **896 customers** (`15.24%`), personalized follow-up bundles can shift this segment into `Loyal Customers`.

---

## Dashboard Preview

> *Add screenshots exported from Power BI Desktop into an `images/` folder and link them below:*
> - `images/dashboard_revenue_view.png`
> - `images/dashboard_customer_view.png`

---

## Repository Structure

```text
ikea-retail-rfm-churn-analytics/
├── EcommerceCustomerAnalytics.sql     # PostgreSQL ingestion, quality checks & deduplication
├── ikea_rfm_churn_analysis.ipynb      # Python RFM scoring, churn flagging & EDA visuals
├── IKEA Dashboard.pbix                # 2-page interactive Power BI dashboard
├── images/                            # Dashboard screenshots for GitHub preview
├── requirements.txt                   # Python dependencies
├── .gitignore                         # Excludes >100MB CSVs and checkpoints
└── README.md                          # Project documentation
```

*Note: Raw and processed CSV files (`online_retail_II`, `RetailCleaned.csv`, `EcommerceDashboard_Final.csv`) exceed GitHub's 100 MB file limit and are excluded via `.gitignore`. This project uses the public UCI / Kaggle Online Retail II transaction dataset.*

---

## How to Run Locally

1. **Database Setup (PostgreSQL):**
   - Load the two annual Online Retail II CSV files (`2009–2010` and `2010–2011`) into PostgreSQL.
   - Run `EcommerceCustomerAnalytics.sql` to create `RetailCombined` and deduplicated `RetailCleaned`, then export `RetailCleaned.csv`.
2. **Python Analysis:**
   ```bash
   pip install -r requirements.txt
   jupyter notebook ikea_rfm_churn_analysis.ipynb
   ```
   - Run all cells to generate RFM segments, churn metrics, charts, and `EcommerceDashboard_Final.csv`.
3. **Power BI Dashboard:**
   - Open `IKEA Dashboard.pbix` in Power BI Desktop and point the data source path to your local `EcommerceDashboard_Final.csv`.
