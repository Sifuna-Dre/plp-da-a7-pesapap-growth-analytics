-- VALIDATION: Count transactions before signup
SELECT COUNT(*) AS transactions_before_signup
        FROM transactions t
        JOIN users u ON t.user_id = u.user_id
        WHERE date(t.txn_date) < date(u.signup_date);

-- A: How many registered users are in each county?
SELECT county, COUNT(*) AS registered_users
        FROM users
        GROUP BY county
        ORDER BY registered_users DESC;

-- B: Which acquisition channels bring in the most users?
SELECT acquisition_channel,
               COUNT(*) AS users_acquired,
               ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM users), 2)
                   AS percentage
        FROM users
        GROUP BY acquisition_channel
        ORDER BY users_acquired DESC;

-- C: Which products generate the most post-signup transaction value?
SELECT t.product,
               COUNT(*) AS transaction_count,
               ROUND(SUM(t.amount), 2) AS total_value
        FROM transactions t
        JOIN users u ON t.user_id = u.user_id
        WHERE date(t.txn_date) >= date(u.signup_date)
        GROUP BY t.product
        ORDER BY total_value DESC;

-- D: What is the average transaction value by product?
SELECT t.product,
               ROUND(AVG(t.amount), 2) AS average_transaction_value
        FROM transactions t
        JOIN users u ON t.user_id = u.user_id
        WHERE date(t.txn_date) >= date(u.signup_date)
        GROUP BY t.product
        ORDER BY average_transaction_value DESC;

-- E: Who are the ten highest-value users?
SELECT t.user_id,
               COUNT(*) AS transaction_count,
               ROUND(SUM(t.amount), 2) AS total_spend
        FROM transactions t
        JOIN users u ON t.user_id = u.user_id
        WHERE date(t.txn_date) >= date(u.signup_date)
        GROUP BY t.user_id
        ORDER BY total_spend DESC
        LIMIT 10;

-- F: How does transaction activity change monthly?
SELECT strftime('%Y-%m', t.txn_date) AS transaction_month,
               COUNT(*) AS transaction_count,
               ROUND(SUM(t.amount), 2) AS transaction_value,
               ROUND(AVG(t.amount), 2) AS average_value
        FROM transactions t
        JOIN users u ON t.user_id = u.user_id
        WHERE date(t.txn_date) >= date(u.signup_date)
        GROUP BY transaction_month
        ORDER BY transaction_month;

-- G: How does monthly user spending compare with the previous month?
WITH monthly_user_spend AS (
            SELECT t.user_id,
                   strftime('%Y-%m', t.txn_date) AS month,
                   SUM(t.amount) AS monthly_spend
            FROM transactions t
            JOIN users u ON t.user_id = u.user_id
            WHERE date(t.txn_date) >= date(u.signup_date)
            GROUP BY t.user_id, month
        ),
        banded AS (
            SELECT user_id, month, monthly_spend,
                   CASE
                       WHEN monthly_spend < 1000 THEN 'Low'
                       WHEN monthly_spend < 5000 THEN 'Medium'
                       ELSE 'High'
                   END AS spending_band
            FROM monthly_user_spend
        ),
        compared AS (
            SELECT user_id, month, monthly_spend, spending_band,
                   LAG(monthly_spend) OVER (
                       PARTITION BY user_id ORDER BY month
                   ) AS previous_month_spend
            FROM banded
        )
        SELECT month, spending_band,
               COUNT(*) AS users,
               ROUND(AVG(monthly_spend), 2) AS average_spend,
               ROUND(AVG(previous_month_spend), 2) AS previous_average_spend,
               CASE
                   WHEN AVG(monthly_spend) > AVG(previous_month_spend)
                       THEN 'Increase'
                   WHEN AVG(monthly_spend) < AVG(previous_month_spend)
                       THEN 'Decrease'
                   ELSE 'No previous comparison or unchanged'
               END AS trend
        FROM compared
        GROUP BY month, spending_band
        ORDER BY month, spending_band;

-- H: How does monthly product value compare with the previous month?
WITH monthly_product AS (
            SELECT t.product,
                   strftime('%Y-%m', t.txn_date) AS month,
                   SUM(t.amount) AS monthly_value
            FROM transactions t
            JOIN users u ON t.user_id = u.user_id
            WHERE date(t.txn_date) >= date(u.signup_date)
            GROUP BY t.product, month
        ),
        compared AS (
            SELECT product, month, monthly_value,
                   LAG(monthly_value) OVER (
                       PARTITION BY product ORDER BY month
                   ) AS previous_value
            FROM monthly_product
        )
        SELECT product, month,
               ROUND(monthly_value, 2) AS monthly_value,
               ROUND(previous_value, 2) AS previous_value,
               CASE
                   WHEN previous_value IS NULL THEN 'No previous month'
                   WHEN monthly_value > previous_value THEN 'Increase'
                   WHEN monthly_value < previous_value THEN 'Decrease'
                   ELSE 'Unchanged'
               END AS performance
        FROM compared
        ORDER BY product, month;

