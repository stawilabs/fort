-- 0002: add created_by / modified_by audit columns
--
-- pitabwire/frame v1.94.x added CreatedBy and ModifiedBy fields to data.BaseModel.
-- All explicitly-created tables using BaseModel need the matching columns.
-- (Tables created via AutoMigrate already get them automatically.)

ALTER TABLE delivery_events       ADD COLUMN IF NOT EXISTS created_by  VARCHAR(50);
ALTER TABLE delivery_events       ADD COLUMN IF NOT EXISTS modified_by VARCHAR(50);

ALTER TABLE complaint_events      ADD COLUMN IF NOT EXISTS created_by  VARCHAR(50);
ALTER TABLE complaint_events      ADD COLUMN IF NOT EXISTS modified_by VARCHAR(50);

ALTER TABLE dmarc_records         ADD COLUMN IF NOT EXISTS created_by  VARCHAR(50);
ALTER TABLE dmarc_records         ADD COLUMN IF NOT EXISTS modified_by VARCHAR(50);

ALTER TABLE reputation_snapshots  ADD COLUMN IF NOT EXISTS created_by  VARCHAR(50);
ALTER TABLE reputation_snapshots  ADD COLUMN IF NOT EXISTS modified_by VARCHAR(50);

ALTER TABLE policy_decisions      ADD COLUMN IF NOT EXISTS created_by  VARCHAR(50);
ALTER TABLE policy_decisions      ADD COLUMN IF NOT EXISTS modified_by VARCHAR(50);
