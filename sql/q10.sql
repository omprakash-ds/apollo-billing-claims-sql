WITH daily_claims AS (
    SELECT
        submitted_date,
        ROUND(SUM(claimed_amount), 2) AS daily_claimed_value
    FROM claims
    GROUP BY submitted_date
)
SELECT
    submitted_date,
    daily_claimed_value,
    ROUND(SUM(daily_claimed_value) OVER (
        ORDER BY submitted_date ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS running_claimed_value,
    ROUND(AVG(daily_claimed_value) OVER (
        ORDER BY submitted_date ASC
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS moving_7day_avg
FROM daily_claims
ORDER BY submitted_date ASC;
