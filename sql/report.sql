SELECT
    ins.insurer_name,
    bce.severity,
    COUNT(bce.exception_id) AS open_exception_count,
    ROUND(SUM(bce.exception_amount), 2) AS total_exception_value,
    MAX(CAST(ROUND(julianday('2026-07-05') - julianday(c.submitted_date)) AS INTEGER)) AS oldest_claim_age_days
FROM billing_claim_exceptions bce
JOIN insurers ins ON bce.insurer_id = ins.insurer_id
JOIN claims c ON bce.claim_id = c.claim_id
WHERE bce.status = 'OPEN'
GROUP BY
    ins.insurer_name,
    bce.severity
ORDER BY
    CASE bce.severity
        WHEN 'CRITICAL' THEN 1
        WHEN 'HIGH' THEN 2
        WHEN 'MEDIUM' THEN 3
        WHEN 'LOW' THEN 4
        ELSE 5
    END ASC,
    open_exception_count DESC,
    total_exception_value DESC,
    oldest_claim_age_days DESC,
    ins.insurer_name ASC;
