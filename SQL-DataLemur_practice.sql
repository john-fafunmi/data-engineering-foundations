Easy Levels: 
1. SELECT account_id, SUM(CASE WHEN transaction_type = 'Deposit' THEN amount ELSE (-amount) END)
FROM transactions
GROUP BY account_id

Medium Levels: 

Hard Levels: