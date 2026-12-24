
-- Synthetic Enterprise Agentic AI Claims Platform schema
-- PostgreSQL 16+
CREATE TABLE IF NOT EXISTS vehicle_master (
 vehicle_id VARCHAR(30) PRIMARY KEY, vin VARCHAR(17) NOT NULL UNIQUE,
 make VARCHAR(60), model VARCHAR(60), model_year INT, vehicle_status VARCHAR(30),
 home_state CHAR(2)
);
CREATE TABLE IF NOT EXISTS rental_agreements (
 ra_number VARCHAR(30) PRIMARY KEY, vehicle_id VARCHAR(30) REFERENCES vehicle_master(vehicle_id),
 customer_id VARCHAR(30), checkout_date DATE, checkin_date DATE, ra_status VARCHAR(30)
);
CREATE TABLE IF NOT EXISTS claims (
 claim_id VARCHAR(30) PRIMARY KEY, vin VARCHAR(17) NOT NULL, ra_number VARCHAR(30) NOT NULL REFERENCES rental_agreements(ra_number),
 date_of_loss DATE NOT NULL, state_code CHAR(2), claim_status VARCHAR(40), claim_type VARCHAR(40),
 reported_damage_type VARCHAR(50), reported_at DATE, created_by VARCHAR(80), description TEXT,
 UNIQUE(vin, ra_number, date_of_loss)
);
CREATE TABLE IF NOT EXISTS claim_documents (
 document_id VARCHAR(40) PRIMARY KEY, claim_id VARCHAR(30) REFERENCES claims(claim_id),
 document_type VARCHAR(50), s3_bucket VARCHAR(150), s3_key TEXT,
 document_status VARCHAR(30), extracted_text_status VARCHAR(30), uploaded_at DATE
);
CREATE TABLE IF NOT EXISTS ra_vehicle_details (
 ra_number VARCHAR(30) PRIMARY KEY REFERENCES rental_agreements(ra_number),
 check_out_mileage INT, check_in_mileage INT, check_out_condition VARCHAR(50),
 check_in_condition VARCHAR(50), source_system VARCHAR(80), last_verified_at TIMESTAMP
);
CREATE TABLE IF NOT EXISTS billing_rules (
 rule_id VARCHAR(40) PRIMARY KEY, state_code CHAR(2), effective_from DATE, effective_to DATE,
 administrative_fee_type VARCHAR(40), administrative_fee_value NUMERIC(12,2),
 towing_rate_type VARCHAR(60), towing_cap NUMERIC(12,2), tax_rate NUMERIC(7,5),
 rule_version VARCHAR(30), is_active BOOLEAN, notes TEXT
);
CREATE TABLE IF NOT EXISTS billing_records (
 billing_id VARCHAR(40) PRIMARY KEY, claim_id VARCHAR(30) REFERENCES claims(claim_id),
 state_code CHAR(2), damage_amount NUMERIC(12,2), administrative_charge NUMERIC(12,2),
 towing_charge NUMERIC(12,2), other_charges NUMERIC(12,2), tax_amount NUMERIC(12,2),
 proposed_total NUMERIC(12,2), final_approved_total NUMERIC(12,2), billing_status VARCHAR(40),
 rule_version VARCHAR(30)
);
CREATE TABLE IF NOT EXISTS claim_workflows (
 workflow_id VARCHAR(40) PRIMARY KEY, claim_id VARCHAR(30) UNIQUE REFERENCES claims(claim_id),
 current_step VARCHAR(60), workflow_status VARCHAR(40), last_completed_step VARCHAR(60),
 version INT, updated_at TIMESTAMP
);
CREATE TABLE IF NOT EXISTS human_approvals (
 approval_id VARCHAR(60) PRIMARY KEY, claim_id VARCHAR(30) REFERENCES claims(claim_id),
 stage VARCHAR(60), reviewer_id VARCHAR(80), decision VARCHAR(40), comments TEXT, decided_at DATE
);
CREATE TABLE IF NOT EXISTS agent_executions (
 execution_id VARCHAR(80) PRIMARY KEY, claim_id VARCHAR(30) REFERENCES claims(claim_id),
 agent_name VARCHAR(80), execution_status VARCHAR(30), attempt_number INT,
 started_at TIMESTAMP, completed_at TIMESTAMP, error_message TEXT
);
CREATE TABLE IF NOT EXISTS duplicate_check_history (
 duplicate_check_id VARCHAR(40) PRIMARY KEY, claim_id VARCHAR(30) REFERENCES claims(claim_id),
 vin VARCHAR(17), ra_number VARCHAR(30), date_of_loss DATE, match_count INT,
 match_outcome VARCHAR(40), checked_at TIMESTAMP
);
CREATE TABLE IF NOT EXISTS audit_logs (
 audit_id VARCHAR(40) PRIMARY KEY, claim_id VARCHAR(30) REFERENCES claims(claim_id),
 actor_type VARCHAR(30), actor_id VARCHAR(100), action VARCHAR(100),
 old_value TEXT, new_value TEXT, event_timestamp TIMESTAMP
);
CREATE TABLE IF NOT EXISTS historical_recovery_ml_dataset (
 historical_claim_id VARCHAR(40) PRIMARY KEY, state_code CHAR(2), damage_type VARCHAR(50),
 repair_cost NUMERIC(12,2), third_party_identified BOOLEAN, evidence_complete BOOLEAN,
 recovery_success INT, recovered_amount NUMERIC(12,2), days_to_resolution INT
);
