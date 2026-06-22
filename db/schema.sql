-- HireBlind Database Schema
-- Run this in psql after creating the database

-- Drop tables if re-running (dev only)
DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS candidates CASCADE;
DROP TABLE IF EXISTS sessions CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Users table
CREATE TABLE users (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email       VARCHAR(255) UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role        VARCHAR(20) NOT NULL CHECK (role IN ('admin', 'recruiter')),
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Screening sessions (one per job opening)
CREATE TABLE sessions (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_by           UUID REFERENCES users(id) ON DELETE SET NULL,
  job_description_text TEXT NOT NULL,
  title                VARCHAR(255),
  created_at           TIMESTAMPTZ DEFAULT NOW()
);

-- Candidates (one row per uploaded resume per session)
CREATE TABLE candidates (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id            UUID REFERENCES sessions(id) ON DELETE CASCADE,
  anon_code             VARCHAR(50) NOT NULL,        -- "Candidate A", "Candidate B"
  anonymised_text       TEXT,                        -- PII-stripped resume text
  original_filename     VARCHAR(255),
  score_total           NUMERIC(5,2),
  score_breakdown       JSONB,                       -- {skills: 80, experience: 70, relevance: 90}
  rank                  INTEGER,
  explainability_tags   JSONB,                       -- ["Python ✓", "3 yrs exp ✓"]
  confidence_score      NUMERIC(5,2),
  revealed_at           TIMESTAMPTZ,
  revealed_by           UUID REFERENCES users(id),
  created_at            TIMESTAMPTZ DEFAULT NOW()
);

-- Audit log (every important action)
CREATE TABLE audit_logs (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id          UUID REFERENCES sessions(id) ON DELETE SET NULL,
  event_type          VARCHAR(50) NOT NULL,          -- 'pii_stripped','reveal','override','login'
  actor_id            UUID REFERENCES users(id) ON DELETE SET NULL,
  candidate_id        UUID REFERENCES candidates(id) ON DELETE SET NULL,
  pii_fields_removed  JSONB,                         -- ["full_name","email","phone"]
  reason_text         TEXT,                          -- for overrides
  metadata            JSONB,                         -- any extra info
  created_at          TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for common queries
CREATE INDEX idx_candidates_session ON candidates(session_id);
CREATE INDEX idx_audit_session      ON audit_logs(session_id);
CREATE INDEX idx_audit_event        ON audit_logs(event_type);
CREATE INDEX idx_audit_created      ON audit_logs(created_at DESC);

-- Verify
SELECT 'Schema created successfully' AS status;
