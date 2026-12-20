WITH insurer_rejection_rates AS (
    SELECT
        i.insurer_id,
        i.insurer_name,
        COUNT(c.claim_id) AS claim_count,
        ROUND(100.0 * SUM(CASE WHEN c.claim_status = 'REJECTED' THEN 1 ELSE 0 END) / COUNT(c.claim_id), 2) AS rejection_rate_pct
    FROM insurers i
    JOIN claims c ON i.insurer_id = c.insurer_id
    GROUP BY
        i.insurer_id,
        i.insurer_name
)
SELECT
    insurer_id,
    insurer_name,
    claim_count,
    rejection_rate_pct
FROM insurer_rejection_rates
WHERE rejection_rate_pct > (
    SELECT AVG(rejection_rate_pct)
    FROM insurer_rejection_rates
)
ORDER BY rejection_rate_pct DESC, claim_count DESC;
