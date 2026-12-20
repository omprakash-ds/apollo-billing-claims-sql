# Apollo patient billing and insurance claims

A student case study using Python, SQLite and synthetic hospital records. The analysis asks which billing discrepancies need investigation and which claims require follow-up. It uses a fixed review date of 5 July 2026.

[Open the notebook](notebooks/Apollo_Billing_Claims.ipynb) · [Run in Colab](https://colab.research.google.com/github/omprakash-ds/apollo-billing-claims-sql/blob/main/notebooks/Apollo_Billing_Claims.ipynb) · [Browse SQL](sql/)

## Findings from the exercise

The exception rules flagged 652 records across seven categories. A single invoice can trigger several checks, so adding their amounts would overstate potential losses.

| Review queue | Flags |
| --- | ---: |
| Outstanding overdue invoices | 352 |
| Delivered services without a bill | 118 |
| Overdue open claims | 76 |
| Rejected claims | 59 |
| Missing claim submissions | 22 |
| Claim amount mismatches | 13 |
| Duplicate claim references | 12 |

The 118 unbilled service lines total ₹6,00,500 in charges. A billing analyst should check whether these services were invoiced elsewhere before raising a correction. The figure measures flagged charges, not recovered revenue.

## SQL review guide

- [Schema](sql/schema.sql) defines ten core tables plus operational tables, foreign keys and indexes. Visit services use a composite key.
- [Exception rules](sql/exceptions.sql) rebuild the exception table on a disposable exercise database.
- [Outstanding balances](sql/q01.sql), [patient exception sets](sql/q05.sql) and [invoice reconciliation](sql/q08.sql) illustrate joins, aggregation and common table expressions.
- [Insurer rankings](sql/q09.sql), [running totals](sql/q10.sql) and [latest claim updates](sql/q12.sql) use window functions.
- [Follow-up report](sql/report.sql) groups open claim exceptions by insurer and severity.
- [Commit](sql/t1.sql) and [rollback](sql/t2.sql) demonstrate the effect of two test ledger adjustments.

## Reproduce and verify

1. Run the notebook setup through the exception engine in a fresh Colab runtime. The course setup generates synthetic records with seed 20260811 and recreates its own runtime folder. Use a disposable environment.
2. Download the generated apollo_patient_billing_claims.db file. From a checkout of this repository, run `python verify.py /path/to/apollo_patient_billing_claims.db`.
3. The [verifier](verify.py) opens the database read-only and tests an in-memory copy. It checks foreign keys, rebuilds exceptions, checks row counts for 13 queries and the 22-row follow-up report, then tests both transaction outcomes. It needs only the Python standard library.

For the original synthetic fixture, the columns, row counts and first result rows of all 14 reports also matched the notebook expectations. These checks do not compare every result value. The schema alone contains no sample records.

[ER diagram](docs/er_diagram.png) · [Course validation dashboard](docs/dashboard.png)
