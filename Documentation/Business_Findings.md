# Business Findings and Recommendations

**Project:** Digital Product Analytics – Google Merchandise Store (Google Analytics sample)
**Period:** 1 August 2016 – 1 August 2017 (August 2017 has one day and is excluded from monthly figures)
**Author:** Akanksha Gupta

This document explains what the analysis found, the evidence behind each finding, what it suggests the business should do, and where the evidence stops. All figures come from the SQL queries, the Python notebook and the Power BI dashboard in this repository, and they reconcile across all three.

---

## Executive Summary

The store had **903,653 sessions** and **$1,780,149 in revenue**, but only **1.28% of sessions converted**. The analysis points to three areas where revenue is won or lost:

1. **Checkout loses most buyers right after sign-in.** About 70% of sessions that reach Sign in never reach the next step. Once shoppers get past it, nearly all of them finish.
2. **Value is concentrated in a few customers.** The top 20% of customers bring 76% of revenue, and 98.6% of users never buy. The channel that appears most valuable, Referral, turned out to be mostly a labelling effect (see section 2).
3. **Mobile and social traffic rarely convert.** Desktop converts about four times better than mobile, and social brings a quarter of all sessions but less than 0.5% of revenue.

A simple forecasting test also showed that, on this data, the historical average predicts monthly revenue better than a trend model.

---

## 1. Checkout: The Biggest Single Loss Point

**What we found**

| Checkout step | Sessions reaching it | Share reaching the next step |
|---|---|---|
| 1. Basket | 71,192 | – |
| 2. Sign in | 72,081 | 30.3% |
| 3. Your info | 21,860 | 81.1% |
| 4. Payment | 17,726 | 69.7% |
| 5. Review order | 12,360 | 99.4% |
| 6. Order completed | 12,292 | – |

- Only **30.3%** of sessions that reach Sign in go on to Your info. This is the largest drop in the process.
- Once a session reaches Review order, **99.4%** complete the purchase, so the final steps work well.

**Why it matters:** Any improvement at the sign-in step affects more potential buyers than a change anywhere else in checkout.

**Recommendation:** Review what the sign-in step requires. Test **guest checkout** or a shorter sign-in, and measure the share of sessions moving from Sign in to Your info before and after.

**Caveats**
- These counts are sessions that viewed each page, not a strict funnel. Sign in exceeds Basket because people also sign in outside checkout, which inflates the Sign in count and makes the drop look larger than it is for true checkout traffic.
- Page-based counts do not match transaction counts exactly (12,292 sessions reached Order completed; 11,552 sessions recorded a transaction).

*Evidence: Products and Checkout page; `SQL/02_Dashboard_Tables/02_create_dashboard_tables.sql` (page_conversion).*

---

## 2. Acquisition: Where Valuable Traffic Comes From

**What we found**

| Channel | Share of sessions | Share of revenue | Conversion rate |
|---|---|---|---|
| Referral* | 11.6% | 40.3% | 5.08% |
| Direct | 15.8% | 28.0% | 1.44% |
| Organic Search | 42.2% | 21.2% | 0.90% |
| Social | 25.0% | 0.5% | 0.05% |

*Mostly a labelling effect; see the source breakdown below.

- **Referral appears to be the most valuable channel** ($717,600 in revenue, converting at 5.08%), **but a source breakdown changes the picture:**

| Source within Referral | Revenue | Share of referral revenue |
|---|---|---|
| (direct) | $678,848 | ~95% |
| mail.google.com | $24,831 | ~3.5% |
| dealspotr.com | $5,874 | ~0.8% |
| sites.google.com | $5,212 | ~0.7% |
| connect.googleforwork.com | $422 | ~0.1% |

  About 95% of referral revenue has no referring site recorded, most of the rest comes from Google's own domains, and only about $6K comes from a clearly external site. The 40% is real as the data labels it, but it cannot be credited to referral websites.
- **Social** brings a quarter of all sessions (226,117) but only $8,397 in revenue.
- **Desktop converts at 1.58%**, against 0.55% on tablet and 0.41% on mobile.
- The **United States** accounts for about 93% of revenue ($1.66M).

**Why it matters:** Judging channels by traffic would rank Organic Search and Social highest. Judging them by revenue and conversion gives a very different order.

**Recommendations**
1. **Fix channel attribution before using it for budget decisions.** Understand why sessions with no referring site are labelled Referral, and separate internal Google traffic, before comparing channel performance.
2. **Evaluate social by conversions and revenue, not sessions.** Its current traffic produces almost no purchases.
3. **Investigate the mobile purchase experience** with usability testing, since mobile converts at about a quarter of the desktop rate.

**Caveats**
- The data does not show why these sessions are labelled Referral with a "(direct)" source; this needs checking against how the dataset assigns channels.
- Device and channel differences may partly reflect who uses each one (for example, buyers may research on mobile and buy on desktop). The data shows the gap, not its cause.

*Evidence: Acquisition page; queries 57 (channel and device) and 59 (country); `61_Referral_Source_Check.sql` (referral source breakdown).*

---

## 3. Customers: Revenue Rests on a Small Group

**What we found**
- **98.6% of users (704,171 of 714,167) never purchased.**
- The **top 1% of customers** (100 people) generate **31.76%** of revenue; the **top 20%** generate **76.39%**.
- **1,492 High Value customers** (about 15% of customers) account for **71.50%** of revenue.
- **88.37% of customers buy only once** and bring 52.72% of revenue. The **11.63% who buy two or more times** bring **47.28%**, and the 67 customers with 6+ purchases (0.67%) alone bring 19.73%.
- **Highly engaged users' sessions** convert at **3.91%** and earn **$9.34 per session**, compared with 0.50% and $0.44 for one-time users.
- The **median converting session is worth $55.50**, against an **average of $154.59**, so a few large orders lift the average.

**Why it matters:** Losing a small number of top customers would remove a large share of revenue, and the average order value overstates what a typical purchase is worth.

**Recommendations**
1. **Protect repeat and high-value customers** with a retention programme, and track repeat purchase rate as a KPI.
2. **Encourage a second purchase.** Repeat buyers are a small group with an outsized share of revenue, so moving more one-time buyers to a second order is likely to pay off.
3. **Report the median order value alongside the average** in performance reviews.

**Caveats**
- Users are identified by `fullVisitorId`, which tracks a browser or device, not a person, so one customer can appear as several users.
- Engaged users may convert more because they already intended to buy; the data does not show that increasing engagement causes purchases.
- Customer counts differ slightly by definition: 10,022 users had a transaction, 9,996 had revenue above zero (26 users had a transaction with no revenue).

*Evidence: Customers page; queries 48, 53, 54, 55 and 56; `60_Customer_Definition_Check.sql`.*

---

## 4. Products: Price and Volume Both Drive Revenue

**What we found**
- The **Men's Zip Hoodie** earned $47,636 from 944 units at about $50 each.
- The **22 oz Water Bottle** earned $42,995 from 15,206 units at about $2.83 each.
- **Top earners and top converters are different products.** Only the 22 oz Water Bottle appears in both the top 10 by revenue and the top 10 by view-to-purchase rate.

**Why it matters:** Ranking products by revenue alone hides low-priced items that convert well, and high-revenue items that convert poorly.

**Recommendation:** Use both measures when choosing products to promote. Products with a high view-to-purchase rate but low traffic are candidates for more visibility.

*Evidence: Products and Checkout page; queries 51 and 52.*

---

## 5. Timing: Traffic Does Not Equal Revenue

**What we found**
- **November 2016** had the most sessions (113,972) but the lowest conversion rate among complete months (0.81%).
- **April 2017** earned the highest monthly revenue ($222,767.98) with fewer sessions, and also the highest daily revenue volatility. Its average order value rose 53.55% from March, then fell 49.55% in May.
- **Weekdays convert better than weekends:** Friday 1.47% and Monday 1.46%, against 0.80% on Saturday.
- **14 days** were high-revenue outliers.

**Why it matters:** Monthly revenue swings were driven partly by changes in order value, not only by traffic, so traffic targets alone are a weak guide to revenue.

**Recommendation:** Investigate what happened in April 2017 and on the outlier days (large orders, promotions or campaigns). Schedule conversion-focused campaigns on weekdays and test whether weekend performance can be improved.

*Evidence: Executive Overview page; notebook sections on monthly trends, outliers, volatility and revenue drivers; query 46.*

---

## 6. Forecasting: Simple Beat Complex

**What we found**

| Month | Actual revenue | Linear trend | Average baseline |
|---|---|---|---|
| May 2017 | $135,952 | $160,348 | $149,619 |
| Jun 2017 | $127,993 | $162,494 | $149,619 |
| Jul 2017 | $160,740 | $164,639 | $149,619 |
| **MAPE** | | **15.78%** | **11.29%** |

- The linear trend model **overestimated revenue in all three test months**.
- The average of the nine training months was more accurate on every error measure (MAE, RMSE and MAPE).

**Why it matters:** A model that looks more sophisticated is not automatically better. Checking it against a simple benchmark prevented over-confident planning.

**Recommendation:** Use the historical average as the short-term planning baseline until more data is available, and re-test models (including seasonal ones) as history grows.

**Caveat:** The test uses only 12 monthly points with 3 test months, so the result is indicative, not conclusive.

*Evidence: Forecast and Notes page; notebook sections 23 and 24.*

---

## Recommendations by Priority

| Priority | Action | How to measure success |
|---|---|---|
| 1 | Simplify the sign-in step or add guest checkout | Share of sessions moving from Sign in to Your info |
| 2 | Investigate and improve mobile checkout | Mobile conversion rate |
| 3 | Build a repeat-purchase and retention programme | Repeat purchase rate; revenue from repeat customers |
| 4 | Fix channel attribution before channel budget decisions | Share of channel revenue with an identifiable source |
| 5 | Re-evaluate social spend on conversions and revenue | Social conversion rate and revenue per session |
| 6 | Plan with the average baseline; re-test forecasts as data grows | Forecast error (MAPE) on new months |

---

## Limitations

- About one year of sample data from a single online store; results may not generalise to other businesses.
- The analysis identifies patterns and associations; it does not establish causes. Recommendations should be tested (for example, with A/B tests) before full rollout.
- `fullVisitorId` represents a browser or device, not a person.
- First-channel attribution only sees visits within the dataset period.
- Some countries are recorded as "(not set)".
- Transactions are counted as the sum of recorded transactions (12,115); there are 11,552 distinct transaction IDs.
- Product-level revenue ($1,742,047) is 2.14% lower than session-level revenue ($1,780,149) because it excludes order-level amounts.
