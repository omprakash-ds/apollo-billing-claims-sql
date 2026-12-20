BEGIN;

DELETE FROM billing_claim_exceptions;

INSERT INTO billing_claim_exceptions(exception_type,severity,patient_id,visit_id,invoice_id,claim_id,insurer_id,expected_value,actual_value,exception_amount,detected_at,status)
SELECT 'UNBILLED_DELIVERED_SERVICE','HIGH',v.patient_id,vs.visit_id,NULL,NULL,NULL,vs.charge_amount,0,vs.charge_amount,'2026-07-05 06:00:00','OPEN'
FROM visit_services vs JOIN visits v ON v.visit_id=vs.visit_id
LEFT JOIN invoices i ON i.invoice_id=vs.invoice_id
WHERE vs.service_status='DELIVERED' AND i.invoice_id IS NULL;

WITH dups AS (SELECT claim_reference,COUNT(*) n FROM claims GROUP BY claim_reference HAVING COUNT(*)>1)
INSERT INTO billing_claim_exceptions(exception_type,severity,patient_id,visit_id,invoice_id,claim_id,insurer_id,expected_value,actual_value,exception_amount,detected_at,status)
SELECT 'DUPLICATE_CLAIM_REFERENCE','CRITICAL',v.patient_id,v.visit_id,i.invoice_id,c.claim_id,c.insurer_id,1,d.n,c.claimed_amount,'2026-07-05 06:00:00','OPEN'
FROM claims c JOIN dups d ON d.claim_reference=c.claim_reference JOIN invoices i ON i.invoice_id=c.invoice_id JOIN visits v ON v.visit_id=i.visit_id;

INSERT INTO billing_claim_exceptions(exception_type,severity,patient_id,visit_id,invoice_id,claim_id,insurer_id,expected_value,actual_value,exception_amount,detected_at,status)
SELECT 'REJECTED_CLAIM','HIGH',v.patient_id,v.visit_id,i.invoice_id,c.claim_id,c.insurer_id,c.claimed_amount,0,c.claimed_amount,'2026-07-05 06:00:00','OPEN'
FROM claims c JOIN invoices i ON i.invoice_id=c.invoice_id JOIN visits v ON v.visit_id=i.visit_id WHERE c.claim_status='REJECTED';

INSERT INTO billing_claim_exceptions(exception_type,severity,patient_id,visit_id,invoice_id,claim_id,insurer_id,expected_value,actual_value,exception_amount,detected_at,status)
SELECT 'OVERDUE_OPEN_CLAIM','MEDIUM',v.patient_id,v.visit_id,i.invoice_id,c.claim_id,c.insurer_id,ins.sla_days,CAST(julianday('2026-07-05')-julianday(c.submitted_date) AS INTEGER),c.claimed_amount,'2026-07-05 06:00:00','OPEN'
FROM claims c JOIN insurers ins ON ins.insurer_id=c.insurer_id JOIN invoices i ON i.invoice_id=c.invoice_id JOIN visits v ON v.visit_id=i.visit_id
WHERE c.claim_status IN ('SUBMITTED','IN_REVIEW') AND julianday('2026-07-05')-julianday(c.submitted_date)>ins.sla_days;

INSERT INTO billing_claim_exceptions(exception_type,severity,patient_id,visit_id,invoice_id,claim_id,insurer_id,expected_value,actual_value,exception_amount,detected_at,status)
SELECT 'CLAIM_AMOUNT_MISMATCH','HIGH',v.patient_id,v.visit_id,i.invoice_id,c.claim_id,c.insurer_id,i.insurer_share,c.claimed_amount,ABS(c.claimed_amount-i.insurer_share),'2026-07-05 06:00:00','OPEN'
FROM claims c JOIN invoices i ON i.invoice_id=c.invoice_id JOIN visits v ON v.visit_id=i.visit_id
WHERE ABS(c.claimed_amount-i.insurer_share)>1.0;

INSERT INTO billing_claim_exceptions(exception_type,severity,patient_id,visit_id,invoice_id,claim_id,insurer_id,expected_value,actual_value,exception_amount,detected_at,status)
SELECT 'MISSING_CLAIM_SUBMISSION','HIGH',v.patient_id,v.visit_id,i.invoice_id,NULL,pol.insurer_id,i.insurer_share,0,i.insurer_share,'2026-07-05 06:00:00','OPEN'
FROM invoices i JOIN visits v ON v.visit_id=i.visit_id JOIN insurance_policies pol ON pol.policy_id=i.policy_id
LEFT JOIN claims c ON c.invoice_id=i.invoice_id
WHERE i.insurer_share>0 AND c.claim_id IS NULL AND julianday('2026-07-05')-julianday(i.issue_date)>3;

WITH posted AS (
  SELECT invoice_id,SUM(amount) paid_amount FROM payments WHERE payment_status='POSTED' GROUP BY invoice_id
)
INSERT INTO billing_claim_exceptions(exception_type,severity,patient_id,visit_id,invoice_id,claim_id,insurer_id,expected_value,actual_value,exception_amount,detected_at,status)
SELECT 'OVERDUE_OUTSTANDING_INVOICE','MEDIUM',v.patient_id,v.visit_id,i.invoice_id,c.claim_id,c.insurer_id,0,ROUND(i.gross_amount-COALESCE(p.paid_amount,0),2),ROUND(i.gross_amount-COALESCE(p.paid_amount,0),2),'2026-07-05 06:00:00','OPEN'
FROM invoices i JOIN visits v ON v.visit_id=i.visit_id LEFT JOIN posted p ON p.invoice_id=i.invoice_id LEFT JOIN claims c ON c.invoice_id=i.invoice_id
WHERE julianday('2026-07-05')>julianday(i.due_date) AND i.gross_amount-COALESCE(p.paid_amount,0)>0.01;
COMMIT;
