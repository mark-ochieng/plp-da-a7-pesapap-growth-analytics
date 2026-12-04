-- Validation: Identify transactions occurring before user signup

SELECT
    COUNT(*) AS total_transactions,
    SUM(
        CASE
            WHEN t.txn_date < u.signup_date THEN 1
            ELSE 0
        END
    ) AS before_signup_transactions,
    SUM(
        CASE
            WHEN t.txn_date >= u.signup_date THEN 1
            ELSE 0
        END
    ) AS valid_transactions
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id;

-- Question (a): Count registered users in each county

SELECT
    county,
    COUNT(user_id) AS total_users
FROM users
GROUP BY county
ORDER BY total_users DESC;

-- Question (b): Identify the acquisition channels with the most users

SELECT
    acquisition_channel,
    COUNT(user_id) AS total_users
FROM users
GROUP BY acquisition_channel
ORDER BY total_users DESC;

-- Question (c): Calculate total transaction value by product

SELECT
    t.product,
    COUNT(t.txn_id) AS total_transactions,
    SUM(t.amount) AS total_transaction_value
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY total_transaction_value DESC;

-- Question (d): Calculate average transaction amount by product

SELECT
    t.product,
    COUNT(t.txn_id) AS total_transactions,
    ROUND(AVG(t.amount), 2) AS average_transaction_amount
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY average_transaction_amount DESC;

-- Question (e): Identify the top 10 users by transaction value

SELECT
    u.user_id,
    u.county,
    u.acquisition_channel,
    COUNT(t.txn_id) AS total_transactions,
    ROUND(SUM(t.amount), 2) AS total_transaction_value
FROM users u
JOIN transactions t
    ON u.user_id = t.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY
    u.user_id,
    u.county,
    u.acquisition_channel
ORDER BY total_transaction_value DESC
LIMIT 10;

-- Question (f): Calculate monthly transaction volume and value

SELECT
    strftime('%Y-%m', t.txn_date) AS transaction_month,
    COUNT(t.txn_id) AS total_transactions,
    ROUND(SUM(t.amount), 2) AS total_transaction_value,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY strftime('%Y-%m', t.txn_date)
ORDER BY transaction_month;

-- Question (g): Compare monthly transaction value with the previous month

WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS total_revenue
    FROM transactions t
    JOIN users u
        ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY strftime('%Y-%m', t.txn_date)
),

revenue_comparison AS (
    SELECT
        transaction_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY transaction_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)

SELECT
    transaction_month,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(total_revenue - previous_month_revenue, 2) AS revenue_change,
    CASE
        WHEN previous_month_revenue IS NULL THEN 'No Previous Month'
        WHEN total_revenue > previous_month_revenue THEN 'Growth'
        WHEN total_revenue < previous_month_revenue THEN 'Decline'
        ELSE 'No Change'
    END AS growth_status
FROM revenue_comparison
ORDER BY transaction_month;

-- Question (h): Analyse cumulative user registrations over time

WITH monthly_signups AS (
    SELECT
        strftime('%Y-%m', signup_date) AS signup_month,
        COUNT(user_id) AS new_users
    FROM users
    GROUP BY strftime('%Y-%m', signup_date)
),

signup_growth AS (
    SELECT
        signup_month,
        new_users,
        SUM(new_users) OVER (
            ORDER BY signup_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_users,
        LAG(new_users) OVER (
            ORDER BY signup_month
        ) AS previous_month_signups
    FROM monthly_signups
)

SELECT
    signup_month,
    new_users,
    cumulative_users,
    previous_month_signups,
    CASE
        WHEN previous_month_signups IS NULL THEN 'No Previous Month'
        WHEN new_users > previous_month_signups THEN 'Growth'
        WHEN new_users < previous_month_signups THEN 'Decline'
        ELSE 'No Change'
    END AS signup_growth_status
FROM signup_growth
ORDER BY signup_month;
