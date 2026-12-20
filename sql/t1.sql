BEGIN;
INSERT INTO billing_adjustment_ledger (
    adjustment_id,
    invoice_id,
    patient_id,
    adjustment_type,
    amount,
    approved_flag,
    adjustment_ts,
    note
)
SELECT
    'ADJ-DEVELOPER-COMMIT',
    i.invoice_id,
    v.patient_id,
    'BILLING_CORRECTION',
    -250.00,
    1,
    '2026-07-05 14:00:00',
    'Approved duplicate-service correction'
FROM invoices i
JOIN visits v ON i.visit_id = v.visit_id
WHERE i.invoice_id = 'INV00001';
COMMIT;
