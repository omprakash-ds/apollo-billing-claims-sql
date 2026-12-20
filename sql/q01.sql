SELECT
    i.invoice_id,
    p.patient_id,
    p.full_name,
    i.gross_amount,
    ROUND(i.gross_amount - COALESCE(SUM(pay.amount), 0), 2) AS outstanding_balance
FROM invoices i
JOIN visits v ON i.visit_id = v.visit_id
JOIN patients p ON v.patient_id = p.patient_id
LEFT JOIN payments pay
    ON i.invoice_id = pay.invoice_id
   AND pay.payment_status = 'POSTED'
GROUP BY
    i.invoice_id,
    p.patient_id,
    p.full_name,
    i.gross_amount
HAVING outstanding_balance > 0
ORDER BY outstanding_balance DESC, i.invoice_id ASC
LIMIT 8;
