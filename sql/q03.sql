SELECT
    i.invoice_id,
    ins.insurer_name,
    i.insurer_share AS expected_insurer_share,
    ROUND(COALESCE(SUM(c.approved_amount), 0.0), 2) AS approved_claim_value,
    CASE
        WHEN ABS(i.insurer_share - COALESCE(SUM(c.approved_amount), 0.0)) <= 0.01 THEN 'RECONCILED'
        ELSE 'MISMATCHED'
    END AS reconciliation_status
FROM invoices i
JOIN insurance_policies pol ON i.policy_id = pol.policy_id
JOIN insurers ins ON pol.insurer_id = ins.insurer_id
LEFT JOIN claims c ON i.invoice_id = c.invoice_id
WHERE i.insurer_share > 0
GROUP BY
    i.invoice_id,
    ins.insurer_name,
    i.insurer_share
HAVING reconciliation_status = 'MISMATCHED'
ORDER BY i.invoice_id ASC
LIMIT 20;
