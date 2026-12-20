SELECT
    vs.visit_id,
    vs.service_line_no,
    p.patient_id,
    p.full_name,
    s.service_name,
    vs.charge_amount
FROM visit_services vs
JOIN visits v ON vs.visit_id = v.visit_id
JOIN patients p ON v.patient_id = p.patient_id
JOIN services s ON vs.service_id = s.service_id
LEFT JOIN invoices i ON vs.invoice_id = i.invoice_id
WHERE vs.service_status = 'DELIVERED'
  AND i.invoice_id IS NULL
ORDER BY vs.charge_amount DESC, vs.visit_id ASC, vs.service_line_no ASC
LIMIT 15;
