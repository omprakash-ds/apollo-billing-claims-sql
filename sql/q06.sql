SELECT
    i.insurer_id,
    UPPER(i.insurer_name) AS insurer_name_upper,
    SUBSTR(i.insurer_name, 1, 12) AS insurer_short_name,
    COUNT(c.claim_id) AS claim_count,
    ROUND(100.0 * SUM(CASE WHEN c.claim_status = 'REJECTED' THEN 1 ELSE 0 END) / COUNT(c.claim_id), 2) AS rejection_rate_pct,
    CAST(ROUND(julianday('2026-07-05') - julianday(MAX(c.last_status_date))) AS INTEGER) AS days_since_latest_update,
    CASE
        WHEN (100.0 * SUM(CASE WHEN c.claim_status = 'REJECTED' THEN 1 ELSE 0 END) / COUNT(c.claim_id)) >= 25.0 THEN 'HIGH'
        WHEN (100.0 * SUM(CASE WHEN c.claim_status = 'REJECTED' THEN 1 ELSE 0 END) / COUNT(c.claim_id)) >= 15.0 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS risk_band
FROM insurers i
JOIN claims c ON i.insurer_id = c.insurer_id
GROUP BY
    i.insurer_id,
    i.insurer_name
ORDER BY rejection_rate_pct DESC, claim_count DESC;
