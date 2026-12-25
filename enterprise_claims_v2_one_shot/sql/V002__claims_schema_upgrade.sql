-- V002__claims_schema_upgrade.sql
-- Target: existing PostgreSQL database agentic_ai_db
-- Run only after taking and verifying a pg_dump backup.
-- This migration preserves existing rows. It does not overwrite historical billing values.
BEGIN;

ALTER TABLE claims
    ADD COLUMN IF NOT EXISTS vehicle_id VARCHAR(30),
    ADD COLUMN IF NOT EXISTS additional_properties JSONB NOT NULL DEFAULT '{}'::jsonb,
    ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP,
    ADD COLUMN IF NOT EXISTS closed_at TIMESTAMP;

UPDATE claims c
SET vehicle_id = ra.vehicle_id
FROM rental_agreements ra
WHERE ra.ra_number = c.ra_number
  AND c.vehicle_id IS NULL;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM claims WHERE vehicle_id IS NULL) THEN
        RAISE EXCEPTION 'Migration stopped: one or more claims could not be mapped to vehicle_id';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM claims c
        JOIN rental_agreements ra ON ra.ra_number = c.ra_number
        JOIN vehicle_master vm ON vm.vehicle_id = ra.vehicle_id
        WHERE c.vin <> vm.vin
    ) THEN
        RAISE EXCEPTION 'Migration stopped: VIN/RA relationship mismatch exists';
    END IF;
END $$;

ALTER TABLE claims
    ALTER COLUMN vehicle_id SET NOT NULL;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'uq_vehicle_master_vehicle_id_vin') THEN
        ALTER TABLE vehicle_master
            ADD CONSTRAINT uq_vehicle_master_vehicle_id_vin UNIQUE (vehicle_id, vin);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'uq_rental_agreements_ra_vehicle') THEN
        ALTER TABLE rental_agreements
            ADD CONSTRAINT uq_rental_agreements_ra_vehicle UNIQUE (ra_number, vehicle_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_claims_vehicle_vin') THEN
        ALTER TABLE claims
            ADD CONSTRAINT fk_claims_vehicle_vin
            FOREIGN KEY (vehicle_id, vin)
            REFERENCES vehicle_master(vehicle_id, vin);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_claims_ra_vehicle') THEN
        ALTER TABLE claims
            ADD CONSTRAINT fk_claims_ra_vehicle
            FOREIGN KEY (ra_number, vehicle_id)
            REFERENCES rental_agreements(ra_number, vehicle_id);
    END IF;
END $$;

ALTER TABLE billing_records
    ADD COLUMN IF NOT EXISTS storage_charge NUMERIC(12,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS rental_loss_charge NUMERIC(12,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS discount_amount NUMERIC(12,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS currency_code CHAR(3) NOT NULL DEFAULT 'USD',
    ADD COLUMN IF NOT EXISTS billed_at TIMESTAMP,
    ADD COLUMN IF NOT EXISTS approved_at TIMESTAMP;

CREATE TABLE IF NOT EXISTS claim_vehicle_snapshot (
    snapshot_id VARCHAR(40) PRIMARY KEY,
    claim_id VARCHAR(30) NOT NULL UNIQUE REFERENCES claims(claim_id),
    vehicle_id VARCHAR(30) NOT NULL,
    vin VARCHAR(17) NOT NULL,
    make VARCHAR(60),
    model VARCHAR(60),
    model_year INT,
    vehicle_status VARCHAR(30),
    home_state CHAR(2),
    source_snapshot JSONB,
    captured_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (vehicle_id, vin) REFERENCES vehicle_master(vehicle_id, vin)
);

CREATE TABLE IF NOT EXISTS claim_rental_snapshot (
    snapshot_id VARCHAR(40) PRIMARY KEY,
    claim_id VARCHAR(30) NOT NULL UNIQUE REFERENCES claims(claim_id),
    ra_number VARCHAR(30) NOT NULL,
    customer_id VARCHAR(30),
    checkout_date DATE,
    checkin_date DATE,
    ra_status VARCHAR(30),
    check_out_mileage INT,
    check_in_mileage INT,
    check_out_condition VARCHAR(50),
    check_in_condition VARCHAR(50),
    source_snapshot JSONB,
    captured_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ra_number) REFERENCES rental_agreements(ra_number)
);

CREATE TABLE IF NOT EXISTS claim_incident_details (
    incident_id VARCHAR(40) PRIMARY KEY,
    claim_id VARCHAR(30) NOT NULL UNIQUE REFERENCES claims(claim_id),
    incident_time TIMESTAMP,
    incident_location TEXT,
    incident_city VARCHAR(100),
    incident_state CHAR(2),
    incident_zip VARCHAR(15),
    accident_description TEXT,
    police_report_number VARCHAR(80),
    police_report_available BOOLEAN,
    third_party_involved BOOLEAN,
    injuries_reported BOOLEAN,
    weather_condition VARCHAR(60),
    road_condition VARCHAR(60),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS claim_parties (
    claim_party_id VARCHAR(40) PRIMARY KEY,
    claim_id VARCHAR(30) NOT NULL REFERENCES claims(claim_id),
    party_role VARCHAR(50) NOT NULL,
    party_type VARCHAR(50),
    external_party_id VARCHAR(80),
    party_name VARCHAR(150),
    company_name VARCHAR(150),
    phone VARCHAR(40),
    email VARCHAR(254),
    address_json JSONB,
    insurance_company VARCHAR(150),
    policy_number VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS claim_estimates (
    estimate_id VARCHAR(40) PRIMARY KEY,
    claim_id VARCHAR(30) NOT NULL REFERENCES claims(claim_id),
    estimate_type VARCHAR(50) NOT NULL,
    estimated_amount NUMERIC(12,2) NOT NULL,
    approved_amount NUMERIC(12,2),
    estimate_status VARCHAR(40),
    source_document_id VARCHAR(40) REFERENCES claim_documents(document_id),
    vendor_name VARCHAR(150),
    estimate_date DATE,
    currency_code CHAR(3) NOT NULL DEFAULT 'USD',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (estimated_amount >= 0),
    CHECK (approved_amount IS NULL OR approved_amount >= 0)
);

CREATE TABLE IF NOT EXISTS claim_financial_transactions (
    transaction_id VARCHAR(40) PRIMARY KEY,
    claim_id VARCHAR(30) NOT NULL REFERENCES claims(claim_id),
    transaction_type VARCHAR(40) NOT NULL,
    amount NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
    currency_code CHAR(3) NOT NULL DEFAULT 'USD',
    transaction_date DATE NOT NULL,
    payer VARCHAR(150),
    payment_reference VARCHAR(100),
    transaction_status VARCHAR(40) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS claim_field_config (
    field_config_id VARCHAR(40) PRIMARY KEY,
    field_name VARCHAR(100) NOT NULL UNIQUE,
    display_name VARCHAR(150) NOT NULL,
    data_type VARCHAR(30) NOT NULL,
    field_source VARCHAR(50) NOT NULL,
    is_required BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    validation_rule JSONB NOT NULL DEFAULT '{}'::jsonb,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS claim_mapping_config (
    mapping_id VARCHAR(40) PRIMARY KEY,
    target_field VARCHAR(100) NOT NULL,
    source_table VARCHAR(100) NOT NULL,
    source_field VARCHAR(100) NOT NULL,
    mapping_type VARCHAR(30) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    priority INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS claim_validation_rules (
    validation_rule_id VARCHAR(40) PRIMARY KEY,
    rule_name VARCHAR(150) NOT NULL,
    field_name VARCHAR(150),
    rule_type VARCHAR(50) NOT NULL,
    rule_expression JSONB NOT NULL DEFAULT '{}'::jsonb,
    error_message TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_claim_estimates_claim_id ON claim_estimates(claim_id);
CREATE INDEX IF NOT EXISTS idx_claim_fin_tx_claim_date ON claim_financial_transactions(claim_id, transaction_date);
CREATE INDEX IF NOT EXISTS idx_claim_parties_claim_id ON claim_parties(claim_id);
CREATE INDEX IF NOT EXISTS idx_claims_vehicle_id ON claims(vehicle_id);
CREATE INDEX IF NOT EXISTS idx_claims_ra_dol ON claims(ra_number, date_of_loss);

COMMIT;
