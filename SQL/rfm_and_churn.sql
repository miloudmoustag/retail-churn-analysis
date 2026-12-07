--chaking the medain of the gab betwen prechues 
WITH invoice_dates AS (
        SELECT DISTINCT
            customer_id,
            invoice_no,
            invoice_date::timestamp AS invoice_date
        FROM raw_invoices
        WHERE customer_id IS NOT NULL
    ),
    ordered_purchases AS (
        SELECT
            customer_id,
            invoice_date,
            LAG(invoice_date) OVER (PARTITION BY customer_id ORDER BY invoice_date) AS prev_purchase
        FROM invoice_dates
    )
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY (invoice_date - prev_purchase)) AS median_gap
    FROM ordered_purchases
    WHERE prev_purchase IS NOT NULL;
--chaking the p50 , p75 , p90 of the  gab betwen prechues 
WITH invoice_dates AS (
        SELECT DISTINCT customer_id, invoice_no, invoice_date::timestamp AS invoice_date
        FROM raw_invoices
        WHERE customer_id IS NOT NULL
    ),
    ordered_purchases AS (
        SELECT customer_id, invoice_date,
               LAG(invoice_date) OVER (PARTITION BY customer_id ORDER BY invoice_date) AS prev_purchase
        FROM invoice_dates
    )
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY (invoice_date - prev_purchase)) AS p50,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY (invoice_date - prev_purchase)) AS p75,
        PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY (invoice_date - prev_purchase)) AS p90
    FROM ordered_purchases
    WHERE prev_purchase IS NOT NULL;
--make a data frame of the gabs betwen  prechues 
    WITH invoice_dates AS (
        SELECT DISTINCT customer_id, invoice_no, invoice_date::timestamp AS invoice_date
        FROM raw_invoices
        WHERE customer_id IS NOT NULL
    ),
    ordered_purchases AS (
        SELECT customer_id, invoice_date,
               LAG(invoice_date) OVER (PARTITION BY customer_id ORDER BY invoice_date) AS prev_purchase
        FROM invoice_dates
    )
    SELECT customer_id,
           EXTRACT(EPOCH FROM (invoice_date - prev_purchase)) / 86400 AS gap_days
    FROM ordered_purchases
    WHERE prev_purchase IS NOT NULL;

--chaking the 90 days gab as the churn threshold.
UPDATE customer_summery
SET churned = recency_days > 90;
--upteding the threshold to 114 day 
UPDATE customer_summery
  SET churned = recency_days > 114;