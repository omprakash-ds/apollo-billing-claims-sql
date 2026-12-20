WITH billed_services AS (
    SELECT
        invoice_id,
        ROUND(SUM(charge_amount), 2) AS billed_service_value
    FROM visit_services
    WHERE invoice_id IS NOT NULL
    GROUP BY invoice_id
),
posted_payments AS (
    SELECT
        invoice_id,
        ROUND(SUM(amount), 2) AS posted_payment_value
    FROM payments
    WHERE payment_status = 'POSTED'
    GROUP BY invoice_id
),
claims_agg AS (
    SELECT
        invoice_id,
        ROUND(SUM(claimed_amount), 2) AS total_claimed
    FROM claims
    GROUP BY invoice_id
)
SELECT
    i.invoice_id,
    COALESCE(bs.billed_service_value, 0.0) AS billed_service_value,
    i.gross_amount AS invoice_gross,
    COALESCE(ca.total_claimed, 0.0) AS total_claimed,
    COALESCE(pp.posted_payment_value, 0.0) AS posted_payment_value,
    ROUND(i.gross_amount - COALESCE(pp.posted_payment_value, 0.0), 2) AS outstanding_balance,
    CASE
        WHEN ROUND(i.gross_amount - COALESCE(pp.posted_payment_value, 0.0), 2) <= 0.01 THEN 'FULLY_PAID'
        WHEN COALESCE(pp.posted_payment_value, 0.0) > 0 THEN 'PARTIALLY_PAID'
        ELSE 'OUTSTANDING'
    END AS control_status
FROM invoices i
LEFT JOIN billed_services bs ON i.invoice_id = bs.invoice_id
LEFT JOIN posted_payments pp ON i.invoice_id = pp.invoice_id
LEFT JOIN claims_agg ca ON i.invoice_id = ca.invoice_id
ORDER BY outstanding_balance DESC, i.invoice_id ASC
LIMIT 20;
