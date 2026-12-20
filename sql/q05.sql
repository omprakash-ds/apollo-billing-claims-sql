SELECT patient_id, full_name
FROM (
    -- Population 1: Patients with rejected claims
    SELECT DISTINCT p.patient_id, p.full_name
    FROM patients p
    JOIN visits v ON p.patient_id = v.patient_id
    JOIN invoices i ON v.visit_id = i.visit_id
    JOIN claims c ON i.invoice_id = c.invoice_id
    WHERE c.claim_status = 'REJECTED'

    INTERSECT

    -- Population 2: Patients with outstanding invoices
    SELECT DISTINCT p.patient_id, p.full_name
    FROM patients p
    JOIN visits v ON p.patient_id = v.patient_id
    JOIN invoices i ON v.visit_id = i.visit_id
    LEFT JOIN payments pay
        ON i.invoice_id = pay.invoice_id
       AND pay.payment_status = 'POSTED'
    GROUP BY p.patient_id, p.full_name, i.invoice_id, i.gross_amount
    HAVING (i.gross_amount - COALESCE(SUM(pay.amount), 0.0)) > 0.01
)
ORDER BY patient_id ASC;
