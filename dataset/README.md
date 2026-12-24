# Synthetic Claims Agentic AI Dataset

This package contains fictional, synthetic records for development and testing. It is NOT Hertz production data and must not be represented as such.

## Contents
- vehicle_master.csv: vehicle/VIN reference data
- rental_agreements.csv: RA and customer/vehicle relationships
- claims.csv: claim intake and master claim records
- claim_documents.csv: document metadata and mock S3 object keys (no actual PDFs included)
- ra_vehicle_details.csv: check-in/check-out mileage and condition
- billing_rules.csv: illustrative state rules; NOT real legal or Hertz billing rules
- billing_records.csv: example billing components and statuses
- human_approvals.csv: mock HIL decisions
- claim_workflows.csv: workflow state snapshots
- agent_executions.csv: agent execution history
- duplicate_check_history.csv: duplicate check outcomes
- audit_logs.csv: synthetic audit events
- historical_recovery_ml_dataset.csv: synthetic ML training data
- schema.sql: PostgreSQL table definitions

## Suggested PostgreSQL import order
1. Run schema.sql
2. vehicle_master.csv
3. rental_agreements.csv
4. claims.csv
5. claim_documents.csv
6. ra_vehicle_details.csv
7. billing_rules.csv
8. billing_records.csv
9. claim_workflows.csv
10. human_approvals.csv
11. agent_executions.csv
12. duplicate_check_history.csv
13. audit_logs.csv
14. historical_recovery_ml_dataset.csv

Import CSVs with PostgreSQL COPY or pgAdmin Import/Export. CSV headers match table column names.

## Important limitations
- Records are generated for software development and demonstration only.
- S3 keys are placeholders; no documents are included.
- Billing rules are fabricated placeholders and must be replaced by approved business rules.
- ML labels and outcomes are synthetic and cannot support claims about real-world predictive performance.
- Some generated claims intentionally have varied statuses and missing/partial evidence to test exception paths.
- Exact duplicate cases are not intentionally inserted into claims because the database has a unique constraint on VIN + RA + DOL. Add separate duplicate test fixtures before testing the duplicate-found branch.
