# Digital Product Analytics: Google Analytics E-commerce Analysis

End-to-end analysis of one year of e-commerce website data, from raw sessions in **Google BigQuery** to a **Python** analysis notebook and a five-page **Power BI** dashboard.

The project answers one question: **where does this website's revenue come from, and where does it leak?** It looks at traffic, conversion, checkout, products, customers and forecasting, and every headline number reconciles across SQL, Python and Power BI.

![Executive Overview](Images/01_executive_overview.png)

---

## Contents

- [Dataset](#dataset)
- [Tools](#tools)
- [Repository Structure](#repository-structure)
- [Workflow](#workflow)
- [Key Metrics](#key-metrics)
- [Key Findings](#key-findings)
- [Recommendations](#recommendations)
- [Dashboard](#dashboard)
- [Data Quality and Reconciliation](#data-quality-and-reconciliation)
- [Limitations](#limitations)
- [How to Reproduce](#how-to-reproduce)
- [Author](#author)

---

## Dataset

| Item | Detail |
|---|---|
| Source | `bigquery-public-data.google_analytics_sample.ga_sessions_*` (Google Merchandise Store) |
| Period | 1 August 2016 – 1 August 2017 (366 daily tables) |
| Grain | One row per session, with nested hits and products |
| Size | 903,653 sessions from 714,167 users |
| Note | August 2017 contains only one day and is treated as a partial month |

---

## Tools

- **Google BigQuery (SQL):** data extraction, cleaning and aggregation; dashboard tables
- **Python (Pandas, NumPy, Matplotlib, scikit-learn):** data audit, trend and outlier analysis, revenue drivers, forecasting
- **Power BI:** data model, DAX measures and a five-page interactive dashboard
- **Jupyter Notebook:** documented analysis

---

## Repository Structure

```
Digital_Product_Analytics/
├── README.md
├── SQL/
│   ├── 01_Exploration/                     # 51 analysis queries (final, corrected versions)
│   └── 02_Dashboard_Tables/
│       ├── 01_create_daily_performance.sql
│       ├── 02_create_dashboard_tables.sql  # Creates the other 10 Power BI tables
│       ├── 60_Customer_Definition_Check.sql
│       └── 61_Referral_Source_Check.sql
├── Notebooks/
│   └── Digital_Product_Analytics_Analysis_Final.ipynb
├── PowerBI/
│   ├── Digital_Product_Analytics_Dashboard.pbix
│   └── Digital_Product_Analytics_Dashboard.pdf
├── Data/
│   └── daily_analytics_data.csv          # Daily dataset exported from the notebook
├── Documentation/
│   └── Business_Findings.md                # Findings, evidence and recommendations
└── Images/                                 # Dashboard screenshots
```

Superseded queries that were found to give incorrect results were replaced by corrected versions and are not included.

---

## Workflow

**1. SQL (BigQuery)**
- Explored the nested GA schema (`hits`, `hits.product`) and built session-, user- and product-level queries.
- Avoided double counting: session totals (`totals.*`) are never summed after `UNNEST(hits)`; hit-level and session-level metrics are calculated in separate CTEs.
- Product views use `eCommerceAction.action_type = '2'` and exclude impressions; purchases use action type `'6'`.
- Users are attributed to the **first channel** they arrived through, so each user is counted once.
- Saved 11 aggregated tables in a `dashboard_data` dataset for Power BI (counts only; all rates are calculated in DAX).

**2. Python (Jupyter)**
- Daily data quality audit: no missing values, duplicate dates or missing calendar dates.
- Monthly and weekday trends, revenue outliers (14 high-revenue days) and daily revenue volatility.
- Month-over-month revenue drivers: transaction volume vs average order value.
- Revenue forecasting with a linear trend model, tested against a simple average baseline.
- Reconciliation: Python totals match BigQuery exactly.

**3. Power BI**
- Imported the 11 BigQuery tables, plus a Calendar table marked as the date table.
- Single-direction one-to-many relationships from Calendar to the date-based tables.
- Rates calculated in DAX as ratios of sums (e.g. `DIVIDE(SUM(converting sessions), SUM(sessions))`), so they stay correct at any level of filtering.
- Five pages: Executive Overview, Acquisition, Products and Checkout, Customers, Forecast and Notes.

---

## Key Metrics

| Metric | Value |
|---|---|
| Sessions | 903,653 |
| Users | 714,167 |
| Sessions with a transaction | 11,552 |
| Transactions | 12,115 |
| Revenue | $1,780,149 |
| Conversion rate | 1.28% |
| Average order value | $146.94 |
| Revenue per session | $1.97 |
| Bounce rate | 49.87% |
| Pages per session | 3.85 |

**Definitions**
- **Conversion rate** = sessions with at least one transaction ÷ total sessions
- **Transactions** = `SUM(totals.transactions)`
- **Revenue** = `totals.totalTransactionRevenue / 1,000,000`
- **Average order value** = revenue ÷ transactions

---

## Key Findings

**Traffic and timing**
- **More traffic does not mean more revenue.** November 2016 had the most sessions (113,972) but the lowest conversion rate among complete months (0.81%). April 2017 earned the highest revenue ($222,767.98) with fewer sessions.
- **Weekdays convert better than weekends:** Friday 1.47% and Monday 1.46%, against 0.80% on Saturday.

**Acquisition**
- **Referral looks like the top channel, but the label is misleading.** It is credited with $717,600 (about 40% of revenue) from about 12% of sessions. A source breakdown showed that about 95% of that revenue has no referring site recorded (source "(direct)"), and most of the rest comes from Google's own domains. Only about $6K comes from a clearly external site, so the revenue cannot be credited to referral websites.
- **Social brings volume, not buyers:** 226,117 sessions converting at 0.05%.
- **Desktop converts about 4 times better than mobile** (1.58% vs 0.41%; tablet 0.55%).
- **The United States generates about 93% of revenue.**

**Products and checkout**
- **The biggest checkout loss is after sign-in.** Sessions fall from about 72K at Sign in to about 22K at Your info, so roughly 70% leave at this step. Of sessions that reach Review order, 99.4% complete the purchase.
- **Revenue comes from price or volume.** The Men's Zip Hoodie earned $47,636 from 944 units at $50.46 each; the 22 oz Water Bottle earned $42,995 from 15,206 units at $2.83 each.
- **Top earners and top converters are different products.** Only the 22 oz Water Bottle appears in both top-10 lists.

**Customers**
- **98.6% of users never purchased.**
- **Revenue is highly concentrated.** The top 1% of customers (100 people) generate 31.76% of revenue, and the top 20% generate 76.39%.
- **Repeat buyers are worth far more than their numbers suggest.** 88.37% of customers buy once and bring 52.72% of revenue; the 67 customers with 6+ purchases (0.67%) bring 19.73%.
- **Engagement goes with conversion.** Sessions of highly engaged users convert at 3.91% and earn $9.34 per session, compared with 0.50% and $0.44 for one-time users.
- **A few large orders lift the average.** The median converting session is worth $55.50, against an average of $154.59.

**Forecasting**
- **A simple average beat the trend model.** Over a May–July 2017 test period, the average of the nine training months predicted revenue more accurately than a linear trend (MAPE 11.29% vs 15.78%). The trend model overestimated all three months, so it added no predictive value on this data.

---

## Recommendations

These follow from the patterns above. They are starting points for investigation and testing, not proven causes.

For the full analysis with evidence and caveats, see [Business Findings](Documentation/Business_Findings.md).

1. **Review the step after sign-in.** About 70% of sessions leave between Sign in and Your info. Look at what this step asks for and test a simpler form or guest checkout.
2. **Investigate mobile checkout.** Mobile converts at about a quarter of the desktop rate. Usability testing of the mobile purchase flow is the first step.
3. **Fix channel attribution before using it for budget decisions.** About 95% of revenue labelled Referral has no referring site recorded, so channel-level revenue should not guide marketing spend until the labelling is understood.
4. **Judge social by conversions, not sessions.** Social drives large traffic with almost no purchases.
5. **Focus on retaining repeat buyers.** A small group of frequent customers brings a large share of revenue, so a retention programme could protect it.
6. **Use the average baseline for short-term planning** until more history is available, and re-test forecasting models as data grows.

---

## Dashboard

| Page | What it shows |
|---|---|
| **1. Executive Overview** | Headline KPIs, monthly revenue and conversion, conversion by day of week |
| **2. Acquisition** | Channel performance, device conversion, repeat and purchasing users by first channel, top countries |
| **3. Products and Checkout** | Top products by revenue and by view-to-purchase rate, checkout steps, volume vs price |
| **4. Customers** | Engagement segments, value segments, purchase frequency, revenue concentration |
| **5. Forecast and Notes** | Forecast test results, model accuracy, data notes and limitations |

<details>
<summary>Dashboard screenshots</summary>

![Executive Overview](Images/01_executive_overview.png)
![Acquisition](Images/02_acquisition.png)
![Products and Checkout](Images/03_products_and_checkout.png)
![Customers](Images/04_customers.png)
![Forecast and Notes](Images/05_forecast_and_notes.png)

</details>

---

## Data Quality and Reconciliation

The same totals were confirmed in BigQuery, Python and Power BI:

| Check | BigQuery | Python | Power BI |
|---|---|---|---|
| Sessions | 903,653 | 903,653 | 903,653 |
| Sessions with a transaction | 11,552 | 11,552 | 11,552 |
| Transactions | 12,115 | 12,115 | 12,115 |
| Revenue | $1,780,149.23 | $1,780,149.23 | $1,780,149 |

Documented differences:
- **Transactions:** 12,115 is the sum of recorded transactions; there are 11,552 distinct transaction IDs. The project uses 12,115 consistently.
- **Revenue:** session-level revenue is $1,780,149; product-level revenue is $1,742,047 (2.14% lower) because product revenue excludes order-level amounts.
- **Customers:** purchase frequency counts users with at least one transaction (10,022); value segments and revenue concentration count users with revenue above zero (9,996). The 26-user difference is users with a recorded transaction but no revenue, confirmed with a dedicated check query.
- **Referral channel:** about 95% of revenue labelled Referral ($678,848 of $717,600) has its source recorded as "(direct)", and most of the remainder comes from Google-owned domains. Checked with `61_Referral_Source_Check.sql`.

---

## Limitations

- About one year of sample data from a single store; results may not generalise.
- August 2017 contains one day and is excluded from monthly analysis.
- Users are identified by `fullVisitorId`, which tracks a browser or device, not a person.
- First-channel attribution only sees visits within the dataset period.
- Some countries are recorded as "(not set)".
- The forecast uses 12 monthly points with a 3-month test, so its accuracy results are indicative only.
- The analysis identifies patterns and associations; it does not establish causes.

---

## How to Reproduce

1. **BigQuery:** create a project and run the scripts in `SQL/02_Dashboard_Tables/` (`01_create_daily_performance.sql`, then `02_create_dashboard_tables.sql`) to build the `dashboard_data` dataset. The source data is public, so no download is needed.
2. **Python:** open `Notebooks/Digital_Product_Analytics_Analysis_Final.ipynb` and run all cells. Querying BigQuery from the notebook requires your own Google Cloud credentials.
3. **Power BI:** open `PowerBI/Digital_Product_Analytics_Dashboard.pbix`, then go to **Transform data → Data source settings** and point the source to your own BigQuery project. To view the dashboard without Power BI, open the PDF in the same folder.

---

## Author

**Akanksha Gupta**

MBA (Sales and Marketing) · ISB Advanced Management Programme in Business Analytics (in progress)

[LinkedIn](https://www.linkedin.com/in/akanksha-gupta-255842270/) · [Email](mailto:akanshagupta09876@gmail.com)
