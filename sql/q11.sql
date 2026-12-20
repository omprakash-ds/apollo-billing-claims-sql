WITH daily_counts AS (
    SELECT
        submitted_date,
        COUNT(claim_id) AS claims_submitted,
        SUM(CASE WHEN claim_status = 'REJECTED' THEN 1 ELSE 0 END) AS rejected_claims,
        ROUND(100.0 * SUM(CASE WHEN claim_status = 'REJECTED' THEN 1 ELSE 0 END) / COUNT(claim_id), 2) AS rejection_rate_pct
    FROM claims
    GROUP BY submitted_date
),
lagged_rates AS (
    SELECT
        submitted_date,
        claims_submitted,
        rejected_claims,
        rejection_rate_pct,
        LAG(rejection_rate_pct) OVER (ORDER BY submitted_date ASC) AS prior_day_rejection_rate
    FROM daily_counts
)
SELECT
    submitted_date,
    claims_submitted,
    rejected_claims,
    rejection_rate_pct,
    prior_day_rejection_rate,
    CASE
        WHEN prior_day_rejection_rate IS NULL THEN NULL
        WHEN prior_day_rejection_rate = 0 THEN NULL
        ELSE ROUND(100.0 * (rejection_rate_pct - prior_day_rejection_rate) / prior_day_rejection_rate, 2)
    END AS rejection_rate_change_pct
FROM lagged_rates
ORDER BY submitted_date ASC;
