SELECT
    i.insurer_id,
    i.insurer_name,
    COUNT(c.claim_id) AS claim_count,
    ROUND(SUM(c.claimed_amount), 2) AS claimed_value,
    ROUND(100.0 * SUM(CASE WHEN c.claim_status = 'REJECTED' THEN 1 ELSE 0 END) / COUNT(c.claim_id), 2) AS rejection_rate_pct
FROM insurers i
JOIN claims c ON i.insurer_id = c.insurer_id
GROUP BY
    i.insurer_id,
    i.insurer_name
HAVING claim_count > 0
ORDER BY rejection_rate_pct DESC, claimed_value DESC;
