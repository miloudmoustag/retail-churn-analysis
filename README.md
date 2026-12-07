# Customer Churn Analysis (Online Retail II)

I built this project to practice a full analysis with SQL, Python and Power BI. The dataset has no churn column, so part of the work was deciding what "churned" should mean.

![Dashboard overview](dashboard/01_overview.png)

## What I found

- 47.5% of customers (5,881 with a known ID) count as churned. That is about £3.08M of past revenue.
- Customers who buy often churn the least (17% vs 70% for low frequency), but they spend so much that this tier still has the most money at risk: £1.30M.
- A win-back campaign for the 314 churned high frequency customers would cost about £4,710 and break even if roughly 4% of them come back.

## The data

Online Retail II from the UCI repository [https://www.kaggle.com/datasets/mashlyn/online-retail-ii-uci]. It is about 1.07 million invoice lines from a UK online gift shop, December 2009 to December 2011. I loaded the raw file as it was into a PostgreSQL database on Neon and did the cleaning afterwards in SQL and Python.

## How I defined churn

There is no churn label, so I looked at the gaps between each customer's orders. The median gap is 15 days, the 75th percentile is 48 days and the 90th is 114 days. I chose 114 days: if someone hasn't ordered for longer than 90% of normal gaps, I count them as churned. I didn't use 48 days because that would flag a lot of normal customers who just buy every month or two.

![Purchase gaps](notebooks/purchase_interval_histogram.png)

My first attempt gave a median gap of 0 days. The table has one row per product, not per order, so I was comparing items from the same invoice. Grouping by invoice first fixed it.

## Cleaning

- About 22% of rows had no customer ID (guest checkouts). I left them out of the customer analysis but kept them in the raw table.
- Cancelled invoices (starting with "C") are subtracted from the customer's revenue.
- Negative quantities that weren't cancellations look like stock adjustments, so I excluded them. I didn't flip them to positive because that would create sales that never happened.
- `invoice_date` loaded as text, so I converted it to a timestamp.

## Results

| Frequency tier | Churn rate | Revenue at risk |
|---|---|---|
| Low | 70.2% | £0.82M |
| Medium | 44.8% | £0.96M |
| High | 17.4% | £1.30M |

Other things I noticed:

- The UK has 2,566 churned customers and £2.70M at risk, but that is only about £1,053 per customer. The churned high frequency customers are worth about £4,151 each, which is why I targeted them.
- The December 2009 cohort kept customers better than later ones (roughly 30 to 50% still active in later months, vs 10 to 25% for most others).
- I ran a Mann-Whitney test on customer revenue for churned vs retained customers, since spend is very skewed. The difference is significant (p < 0.001).

![Cohort retention](notebooks/cohort_retention_heatmap.png)

## Win-back campaign

I assumed £15 per customer for the offer (£4,710 for 314 customers) and that each customer who returns places one more order of their usual size. If all 314 came back that would be about £116,808.

Instead of guessing a response rate, I worked out what is needed to break even:

| Response rate | Net profit |
|---|---|
| 4.03% (break even) | £0 |
| 10% | £6,970.84 |
| 20% | £18,651.69 |

The £15 and the "one more order" are my own assumptions, not real campaign data.

## Dashboard

Power BI, connected to the database. Pages: Overview, Segment Analysis, Geographic View, At-Risk Customers and Recommendation.

![Segment analysis](dashboard/02_segment_analysis.png)
![Geographic view](dashboard/03_geographic_view.png)
![At-risk customers](dashboard/04_at_risk_customers.png)
![Recommendation](dashboard/05_recommendation.png)

## Limitations

- Churn here is estimated, not observed. The data stops in December 2011, so customers whose last order was close to the end can look churned just because the data ended. This probably pushes the 47.5% up.
- Countries with only a few customers show extreme percentages (0% or 100%), so I wouldn't read much into them.
- Guest checkouts (about 22% of rows) aren't in the customer analysis.
- This is observational data, so it shows patterns, not causes.

## Files

```
sql/          queries in the order I ran them
notebooks/    analysis notebook and charts
dashboard/    Power BI file and screenshots
```

## Running it

1. Download the dataset from UCI and create a free Postgres database (I used Neon). Keep the connection string in a secret, not in the code.
2. Run the schema SQL file, then the first part of the notebook to load the raw data.
3. Run the cleaning and RFM/churn SQL files, then the rest of the notebook.

The dashboard was built in Power BI on top of this database. Screenshots of every page are in `dashboard/`.

## Author

[MILOUD MOUSTAGE] | [https://www.linkedin.com/in/miloud-moustage/] | [https://github.com/miloudmoustag]
