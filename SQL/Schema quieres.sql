 --creating the table for row data
 CREATE TABLE IF NOT EXISTS raw_invoices (
            invoice_no VARCHAR(20),
            stock_code VARCHAR(20),
            description TEXT,
            quantity INTEGER,
            invoice_date TIMESTAMP,
            price NUMERIC(10,2),
            customer_id INTEGER,
            country VARCHAR(50)
        );
--creating customer summery table 
CREATE TABLE customer_summery AS
SELECT customer_id,
COUNT(DISTINCT invoice_no ) FILTER(WHERE invoice_no NOT LIKE 'C%') AS frequency,
SUM(quantity * price) AS net_monetary,
MAX(invoice_date) AS last_purchase
FROM raw_invoices
WHERE customer_id IS NOT NULL AND quantity >= 0
GROUP BY customer_id;
-- add a new who indected the state of the customer (churned or not)
ALTER TABLE customer_summery 
ADD COLUMN churned BOOLEAN ;
--Fix: invoice_date was loaded as TEXT instead of TIMESTAMP
ALTER TABLE raw_invoices
ALTER COLUMN invoice_date TYPE TIMESTAMP USING invoice_date::timestamp;
----creating the final customer summery table with all the new data 
CREATE TABLE customerSummery(
customer_id INT PRIMARY KEY,
frequency INT,
net_montery FLOAT,
last_purchus TIMESTAMP,
recency_days INT,
churned BOOLEAN,
las_purc_da_ol DATE,
group_label TEXT,
frequency_tier VARCHAR(10),
monetary_tier VARCHAR(10),
recency_tier VARCHAR(10),
country VARCHAR);
