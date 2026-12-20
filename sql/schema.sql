PRAGMA foreign_keys = ON;

CREATE TABLE patients(
    patient_id TEXT PRIMARY KEY,
    full_name TEXT NOT NULL,
    gender TEXT NOT NULL CHECK(gender IN ('F','M','O')),
    birth_date TEXT NOT NULL,
    city TEXT NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('ACTIVE','INACTIVE'))
);
CREATE TABLE insurers(
    insurer_id TEXT PRIMARY KEY,
    insurer_name TEXT NOT NULL UNIQUE,
    insurer_type TEXT NOT NULL CHECK(insurer_type IN ('PRIVATE','TPA','GOVERNMENT')),
    network_status TEXT NOT NULL CHECK(network_status IN ('IN_NETWORK','OUT_OF_NETWORK')),
    sla_days INTEGER NOT NULL CHECK(sla_days BETWEEN 1 AND 60)
);
CREATE TABLE insurance_policies(
    policy_id TEXT PRIMARY KEY,
    patient_id TEXT NOT NULL REFERENCES patients(patient_id),
    insurer_id TEXT NOT NULL REFERENCES insurers(insurer_id),
    policy_number TEXT NOT NULL UNIQUE,
    coverage_start TEXT NOT NULL,
    coverage_end TEXT NOT NULL,
    coverage_limit REAL NOT NULL CHECK(coverage_limit > 0),
    copay_pct REAL NOT NULL CHECK(copay_pct BETWEEN 0 AND 100),
    policy_status TEXT NOT NULL CHECK(policy_status IN ('ACTIVE','EXPIRED','SUSPENDED'))
);
CREATE TABLE visits(
    visit_id TEXT PRIMARY KEY,
    patient_id TEXT NOT NULL REFERENCES patients(patient_id),
    visit_date TEXT NOT NULL,
    department TEXT NOT NULL,
    visit_type TEXT NOT NULL CHECK(visit_type IN ('OPD','DAY_CARE','EMERGENCY')),
    doctor_name TEXT NOT NULL,
    visit_status TEXT NOT NULL CHECK(visit_status IN ('COMPLETED','CANCELLED','NO_SHOW'))
);
CREATE TABLE services(
    service_id TEXT PRIMARY KEY,
    service_name TEXT NOT NULL,
    service_category TEXT NOT NULL,
    standard_charge REAL NOT NULL CHECK(standard_charge > 0),
    requires_pre_auth INTEGER NOT NULL CHECK(requires_pre_auth IN (0,1))
);
CREATE TABLE invoices(
    invoice_id TEXT PRIMARY KEY,
    visit_id TEXT NOT NULL REFERENCES visits(visit_id),
    policy_id TEXT REFERENCES insurance_policies(policy_id),
    issue_date TEXT NOT NULL,
    due_date TEXT NOT NULL,
    gross_amount REAL NOT NULL CHECK(gross_amount >= 0),
    insurer_share REAL NOT NULL CHECK(insurer_share >= 0),
    patient_share REAL NOT NULL CHECK(patient_share >= 0),
    invoice_status TEXT NOT NULL CHECK(invoice_status IN ('ISSUED','PARTIALLY_PAID','PAID','VOID'))
);
CREATE TABLE visit_services(
    visit_id TEXT NOT NULL REFERENCES visits(visit_id),
    service_line_no INTEGER NOT NULL CHECK(service_line_no > 0),
    service_id TEXT NOT NULL REFERENCES services(service_id),
    service_date TEXT NOT NULL,
    quantity INTEGER NOT NULL CHECK(quantity > 0),
    charge_amount REAL NOT NULL CHECK(charge_amount > 0),
    service_status TEXT NOT NULL CHECK(service_status IN ('ORDERED','DELIVERED','CANCELLED')),
    billed_flag INTEGER NOT NULL CHECK(billed_flag IN (0,1)),
    invoice_id TEXT REFERENCES invoices(invoice_id),
    PRIMARY KEY (visit_id, service_line_no)
);
CREATE TABLE payments(
    payment_id TEXT PRIMARY KEY,
    invoice_id TEXT NOT NULL REFERENCES invoices(invoice_id),
    payment_date TEXT NOT NULL,
    payer_type TEXT NOT NULL CHECK(payer_type IN ('PATIENT','INSURER')),
    amount REAL NOT NULL CHECK(amount > 0),
    payment_status TEXT NOT NULL CHECK(payment_status IN ('POSTED','FAILED','REFUNDED')),
    reference TEXT NOT NULL UNIQUE
);
CREATE TABLE claims(
    claim_id TEXT PRIMARY KEY,
    invoice_id TEXT NOT NULL REFERENCES invoices(invoice_id),
    policy_id TEXT NOT NULL REFERENCES insurance_policies(policy_id),
    insurer_id TEXT NOT NULL REFERENCES insurers(insurer_id),
    claim_reference TEXT NOT NULL,
    submitted_date TEXT NOT NULL,
    claimed_amount REAL NOT NULL CHECK(claimed_amount > 0),
    approved_amount REAL NOT NULL CHECK(approved_amount >= 0),
    paid_amount REAL NOT NULL CHECK(paid_amount >= 0),
    claim_status TEXT NOT NULL CHECK(claim_status IN ('DRAFT','SUBMITTED','IN_REVIEW','APPROVED','PARTIALLY_APPROVED','REJECTED','PAID')),
    last_status_date TEXT NOT NULL,
    rejection_reason TEXT
);
CREATE TABLE claim_updates(
    update_id TEXT PRIMARY KEY,
    claim_id TEXT NOT NULL REFERENCES claims(claim_id),
    update_ts TEXT NOT NULL,
    old_status TEXT NOT NULL,
    new_status TEXT NOT NULL,
    reason_code TEXT,
    source_system TEXT NOT NULL
);
CREATE TABLE billing_adjustment_ledger(
    adjustment_id TEXT PRIMARY KEY,
    invoice_id TEXT NOT NULL REFERENCES invoices(invoice_id),
    patient_id TEXT NOT NULL REFERENCES patients(patient_id),
    adjustment_type TEXT NOT NULL CHECK(adjustment_type IN ('APPROVED_WRITE_OFF','BILLING_CORRECTION','TEMPORARY_REVIEW')),
    amount REAL NOT NULL CHECK(amount <> 0),
    approved_flag INTEGER NOT NULL CHECK(approved_flag IN (0,1)),
    adjustment_ts TEXT NOT NULL,
    note TEXT NOT NULL
);
CREATE TABLE billing_claim_exceptions(
    exception_id INTEGER PRIMARY KEY AUTOINCREMENT,
    exception_type TEXT NOT NULL,
    severity TEXT NOT NULL CHECK(severity IN ('LOW','MEDIUM','HIGH','CRITICAL')),
    patient_id TEXT REFERENCES patients(patient_id),
    visit_id TEXT REFERENCES visits(visit_id),
    invoice_id TEXT REFERENCES invoices(invoice_id),
    claim_id TEXT REFERENCES claims(claim_id),
    insurer_id TEXT REFERENCES insurers(insurer_id),
    expected_value REAL,
    actual_value REAL,
    exception_amount REAL NOT NULL DEFAULT 0,
    detected_at TEXT NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('OPEN','RESOLVED'))
);
CREATE TABLE api_ingestion_runs(
    run_id INTEGER PRIMARY KEY AUTOINCREMENT,
    endpoint TEXT NOT NULL,
    extracted_at TEXT NOT NULL,
    rows_received INTEGER NOT NULL CHECK(rows_received >= 0),
    rows_loaded INTEGER NOT NULL CHECK(rows_loaded >= 0),
    status TEXT NOT NULL CHECK(status IN ('SUCCESS','FAILED')),
    errors TEXT
);
CREATE INDEX idx_visits_patient_date ON visits(patient_id, visit_date);
CREATE INDEX idx_visit_services_invoice ON visit_services(invoice_id, billed_flag);
CREATE INDEX idx_invoices_status_due ON invoices(invoice_status, due_date);
CREATE INDEX idx_payments_invoice_status ON payments(invoice_id, payment_status);
CREATE INDEX idx_claims_insurer_status ON claims(insurer_id, claim_status);
CREATE INDEX idx_claims_invoice ON claims(invoice_id);
CREATE INDEX idx_claim_updates_claim_ts ON claim_updates(claim_id, update_ts);
CREATE INDEX idx_exceptions_status_type ON billing_claim_exceptions(status, exception_type, severity);
