-- Sahaya Voice — SQLite Database Schema
-- Version: 1.0 (Phase 1 MVP)
-- Engine: sqflite (Flutter)
-- Constraints: Offline-only, no cloud, no foreign keys enforced (handled in Dart)

-- ============================================================
-- SYMBOLS TABLE
-- 200 core AAC symbols with fixed grid positions
-- Motor-planning relies on grid_x, grid_y, grid_page NEVER changing
-- ============================================================
CREATE TABLE IF NOT EXISTS symbols (
    id              TEXT PRIMARY KEY,           -- e.g., "bathroom", "eat", "water"
    label_en        TEXT NOT NULL,              -- English label
    label_si        TEXT NOT NULL,              -- Sinhala label (e.g., "බාත්‍රුම")
    label_ta        TEXT NOT NULL,              -- Tamil label (e.g., "குளியலறை")
    category        TEXT NOT NULL,              -- "basic_needs", "food", "feelings", "people", "actions", "places", "objects", "social", "schedule", "help"
    image_path      TEXT NOT NULL,              -- Path in app documents: symbols/{id}.png
    audio_path_si   TEXT,                       -- Parent recording: audio/{id}_si.m4a (nullable until recorded)
    audio_path_ta   TEXT,                       -- Parent recording: audio/{id}_ta.m4a
    audio_path_en   TEXT,                       -- Parent recording: audio/{id}_en.m4a
    grid_x          INTEGER NOT NULL,           -- Column 0-3 (4-column grid)
    grid_y          INTEGER NOT NULL,           -- Row 0-3 (4-row grid = 16 per page)
    grid_page       INTEGER NOT NULL DEFAULT 0, -- Page index (0-based)
    is_core         INTEGER NOT NULL DEFAULT 1, -- 1 = in core 200; 0 = custom added by parent
    usage_count     INTEGER NOT NULL DEFAULT 0, -- Frequency counter for motor-planning optimization (Phase 2)
    created_at      INTEGER NOT NULL            -- Unix timestamp (seconds)
);

-- Index: Fast lookup by fixed grid position (critical for AAC board rendering)
CREATE INDEX IF NOT EXISTS idx_symbols_grid ON symbols(grid_page, grid_y, grid_x);

-- Index: Category filtering
CREATE INDEX IF NOT EXISTS idx_symbols_category ON symbols(category);

-- Index: Core vs custom
CREATE INDEX IF NOT EXISTS idx_symbols_core ON symbols(is_core);

-- ============================================================
-- PROFILES TABLE
-- One row per child using the app
-- ============================================================
CREATE TABLE IF NOT EXISTS profiles (
    id                          TEXT PRIMARY KEY,           -- UUID v4
    child_name                  TEXT NOT NULL,              -- Display name
    photo_path                  TEXT,                       -- Path to child photo (nullable)
    crisis_text_si              TEXT,                       -- Crisis card text Sinhala
    crisis_text_ta              TEXT,                       -- Crisis card text Tamil
    crisis_text_en              TEXT NOT NULL,              -- Crisis card text English (fallback)
    emergency_contact_name      TEXT,                       -- Emergency contact person
    emergency_contact_phone     TEXT,                       -- Phone number for SOS SMS
    sensory_triggers_json       TEXT NOT NULL DEFAULT '[]', -- JSON array of trigger symbol IDs
    preferred_calm_strategy     TEXT,                       -- e.g., "deep_breathing", "weighted_blanket", "quiet_space"
    created_at                  INTEGER NOT NULL            -- Unix timestamp
);

-- ============================================================
-- DAILY_LOGS TABLE
-- Parent 3-tap mood/trigger/resolution logger
-- ============================================================
CREATE TABLE IF NOT EXISTS daily_logs (
    id                      TEXT PRIMARY KEY,           -- UUID v4
    profile_id              TEXT NOT NULL,              -- FK to profiles.id
    date                    INTEGER NOT NULL,           -- Unix timestamp (day-start, 00:00:00)
    mood_emoji              TEXT NOT NULL,              -- Unicode emoji: 😊😐😢😠😰😴
    trigger_symbols_json    TEXT NOT NULL DEFAULT '[]', -- JSON array of symbol IDs that triggered
    resolution_symbols_json TEXT NOT NULL DEFAULT '[]', -- JSON array of symbol IDs that resolved
    note_photo_path         TEXT,                       -- Optional photo note (nullable)
    duration_minutes        INTEGER,                    -- Estimated duration of episode/event
    created_at              INTEGER NOT NULL            -- Unix timestamp
);

-- Index: Filter logs by profile and date
CREATE INDEX IF NOT EXISTS idx_daily_logs_profile_date ON daily_logs(profile_id, date);

-- ============================================================
-- FIRST_THEN_SCHEDULES TABLE
-- 2-slot visual schedule with timer
-- ============================================================
CREATE TABLE IF NOT EXISTS first_then_schedules (
    id              TEXT PRIMARY KEY,           -- UUID v4
    profile_id      TEXT NOT NULL,              -- FK to profiles.id
    first_symbol_id TEXT NOT NULL,              -- FK to symbols.id (First activity)
    then_symbol_id  TEXT NOT NULL,              -- FK to symbols.id (Then activity)
    timer_seconds   INTEGER,                    -- Optional countdown timer (nullable)
    is_completed    INTEGER NOT NULL DEFAULT 0, -- 0 = pending, 1 = completed
    completed_at    INTEGER,                    -- Unix timestamp when marked done
    created_at      INTEGER NOT NULL            -- Unix timestamp
);

-- Index: Active schedules per profile
CREATE INDEX IF NOT EXISTS idx_first_then_profile ON first_then_schedules(profile_id);

-- ============================================================
-- MELTDOWN_LOGS TABLE
-- Parent-facing meltdown episode logging
-- ============================================================
CREATE TABLE IF NOT EXISTS meltdown_logs (
    id                  TEXT PRIMARY KEY,           -- UUID v4
    profile_id          TEXT NOT NULL,              -- FK to profiles.id
    trigger_symbols_json TEXT NOT NULL DEFAULT '[]', -- JSON array of trigger symbol IDs
    resolution_strategy TEXT,                       -- e.g., "deep_breathing", "sensory_break", "change_location"
    duration_seconds    INTEGER,                    -- Actual meltdown duration (logged after)
    parent_note         TEXT,                       -- Free-form parent note (max 500 chars)
    created_at          INTEGER NOT NULL            -- Unix timestamp
);

-- Index: Meltdown history per profile
CREATE INDEX IF NOT EXISTS idx_meltdown_logs_profile ON meltdown_logs(profile_id);

-- ============================================================
-- BLUETOOTH_SHARE_QUEUE TABLE
-- Pending P2P transfers (Wi-Fi Direct / Bluetooth)
-- ============================================================
CREATE TABLE IF NOT EXISTS bluetooth_share_queue (
    id          TEXT PRIMARY KEY,           -- UUID v4
    profile_id  TEXT NOT NULL,              -- FK to profiles.id
    payload_json TEXT NOT NULL,             -- Encrypted JSON payload (<50KB)
    status      TEXT NOT NULL DEFAULT 'pending', -- "pending", "sent", "failed", "received"
    created_at  INTEGER NOT NULL            -- Unix timestamp
);

-- ============================================================
-- SCHEMA VERSION TRACKING
-- Used by DatabaseService for migration management
-- ============================================================
CREATE TABLE IF NOT EXISTS schema_version (
    version     INTEGER PRIMARY KEY,
    applied_at  INTEGER NOT NULL            -- Unix timestamp
);

INSERT OR IGNORE INTO schema_version (version, applied_at) VALUES (1, strftime('%s', 'now'));
