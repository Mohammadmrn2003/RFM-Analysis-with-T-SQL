# Customer Segmentation with RFM Analysis (T-SQL + Python)

A data-driven customer segmentation project using the **RFM model** (Recency, Frequency, Monetary) on the **AdventureWorks2019** database. Raw transactional data is transformed into actionable marketing insights via SQL Server window functions and Python (Pandas) analysis.

## 📌 Overview

- **Dataset:** AdventureWorks2019 (`Sales.SalesOrderHeader`, `Sales.SalesOrderDetail`)
- **Customers analyzed:** 19,119
- **Tools:** Microsoft SQL Server (T-SQL), Python (Pandas), Matplotlib
- **Segmentation:** Rule-based scoring into 5 groups: *High Value, Medium Value, Low Value, Inactive, Lost*

## ⚙️ Methodology

1. **Compute RFM metrics**
   - `Recency` — days since last order (`DATEDIFF` on `MAX(OrderDate)`)
   - `Frequency` — distinct order count (`COUNT(DISTINCT SalesOrderID)`)
   - `Monetary` — total spend (`SUM(LineTotal)`)

2. **Rank customers** using `RANK() OVER(...)` (ascending for R, descending for F & M).

3. **Normalize scores**
   - Inverted rank / max rank for R and F
   - `LOG(1 + Monetary)` + Min-Max normalization for M (handles right-skewed distribution)

4. **Calculate final score**
   - Each component scaled by `1.6666` → `RFM_SCORE` in range [0, 5]

5. **Segment customers** with a `CASE` expression:

   | Segment | RFM Score |
   |---|---|
   | High Value | > 4.5 |
   | Medium Value | > 3.5 |
   | Low Value | > 2.5 |
   | Inactive | > 1.5 |
   | Lost | ≤ 1.5 |

## 📊 Key Results

| Segment | Customers | Share | Avg RFM | Avg Monetary |
|---|---|---|---|---|
| High Value | 42 | 0.22% | 4.60 | 453,286 |
| Medium Value | 1,778 | 9.30% | 3.82 | 30,859 |
| Low Value | 4,495 | 23.51% | 3.03 | 5,833 |
| Inactive | 5,264 | 27.53% | 1.98 | 1,134 |
| Lost | 7,540 | 39.44% | 0.97 | 498 |

**Insight:** Only **0.22%** of customers are High Value, while **90.48%** fall into Low Value, Inactive, or Lost segments — highlighting a strong Pareto pattern and clear opportunities for retention and reactivation campaigns.

## 📈 Interactive Dashboard (Python)

In addition to the SQL-based customer segmentation and Python analysis, I developed an interactive dashboard using **Python and Dash** to provide a visual and interactive overview of customer segmentation results.

The dashboard presents key performance indicators (KPIs), customer segmentation, RFM distributions, and interactive visualizations to help explore customer behavior and identify actionable business insights.

### Dashboard Preview

<p align="center">
  <img src="Dashboard.png" width="100%">
</p>


## 🗂️ Repository Contents

| File | Description |
|---|---|
| `RFMRezaiian.sql` | Full T-SQL pipeline (CTEs + window functions) |
| `sqlRezaiian.ipynb` | Python notebook for data loading, stats, and visualization |
| `report.pdf` | Full project report (Persian) |

## 🚀 Usage

1. Restore the **AdventureWorks2019** database in SQL Server.
2. Run `RFMRezaiian.sql` to generate the segmented customer table.
3. Export results and run `sqlRezaiian.ipynb` for analysis and charts.


## 📚 References

- [AdventureWorks2019 Sample Database](https://learn.microsoft.com/en-us/sql/samples/adventureworks-install-configure)
- [RFM Analysis using Python — GeeksforGeeks](https://www.geeksforgeeks.org/data-analysis/rfm-analysis-analysis-using-python)

---
