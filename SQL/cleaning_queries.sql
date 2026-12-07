-- ecxluding rows with null customer id from the churn alnsises 
 SELECT * FROM  raw_invoices WHERE customer_id IS NOT NULL;
 -- 