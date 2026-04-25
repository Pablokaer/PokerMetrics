-- PokerMetrics - V1 Initial Schema
-- Created with Flyway migrations

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- USERS
-- ============================================================
CREATE TABLE users (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email       VARCHAR(255) UNIQUE NOT NULL,
    password    VARCHAR(255) NOT NULL,
    name        VARCHAR(100),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- USER SETTINGS
-- ============================================================
CREATE TABLE user_settings (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    currency          VARCHAR(10)    NOT NULL DEFAULT 'EUR',
    risk_tolerance    VARCHAR(20)    NOT NULL DEFAULT 'RECOMMENDED',
    monthly_goal      NUMERIC(12,2),
    initial_bankroll  NUMERIC(12,2)  NOT NULL DEFAULT 0.00,
    dark_mode         BOOLEAN        NOT NULL DEFAULT false,
    created_at        TIMESTAMPTZ    NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ    NOT NULL DEFAULT now()
);

-- ============================================================
-- TOURNAMENTS
-- ============================================================
CREATE TABLE tournaments (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID           NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    played_at        DATE           NOT NULL,
    name             VARCHAR(255),
    platform         VARCHAR(100),
    buy_in           NUMERIC(10,2)  NOT NULL CHECK (buy_in >= 0),
    entries          INT            NOT NULL DEFAULT 1 CHECK (entries >= 1),
    tournament_type  VARCHAR(20)    NOT NULL DEFAULT 'MTT',
    result_position  INT,
    prize_won        NUMERIC(10,2)  NOT NULL DEFAULT 0.00 CHECK (prize_won >= 0),
    notes            TEXT,
    created_at       TIMESTAMPTZ    NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ    NOT NULL DEFAULT now()
);

-- ============================================================
-- INDEXES
-- ============================================================
CREATE INDEX idx_tournaments_user_id       ON tournaments(user_id);
CREATE INDEX idx_tournaments_played_at     ON tournaments(played_at DESC);
CREATE INDEX idx_tournaments_user_date     ON tournaments(user_id, played_at DESC);
CREATE INDEX idx_tournaments_type          ON tournaments(tournament_type);
CREATE INDEX idx_tournaments_platform      ON tournaments(platform);
CREATE INDEX idx_user_settings_user_id     ON user_settings(user_id);

-- ============================================================
-- UPDATED_AT TRIGGER
-- ============================================================
CREATE OR REPLACE FUNCTION trigger_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_updated_at_users
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION trigger_set_updated_at();

CREATE TRIGGER set_updated_at_user_settings
    BEFORE UPDATE ON user_settings
    FOR EACH ROW EXECUTE FUNCTION trigger_set_updated_at();

CREATE TRIGGER set_updated_at_tournaments
    BEFORE UPDATE ON tournaments
    FOR EACH ROW EXECUTE FUNCTION trigger_set_updated_at();
