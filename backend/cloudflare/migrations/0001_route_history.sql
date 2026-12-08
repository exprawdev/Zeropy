
-- Zeropy Route History
-- Stores GPS points received from paired Zerocy devices.

CREATE TABLE IF NOT EXISTS route_sessions (
    id TEXT PRIMARY KEY,
    child_id TEXT NOT NULL,
    started_at INTEGER NOT NULL,
    ended_at INTEGER,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    FOREIGN KEY (child_id)
        REFERENCES child_devices(id)
        ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_route_sessions_child_started
ON route_sessions(child_id, started_at);

CREATE TABLE IF NOT EXISTS route_points (
    id TEXT PRIMARY KEY,
    session_id TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    accuracy REAL,
    recorded_at INTEGER NOT NULL,
    created_at INTEGER NOT NULL DEFAULT (unixepoch()),
    FOREIGN KEY (session_id)
        REFERENCES route_sessions(id)
        ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_route_points_session_time
ON route_points(session_id, recorded_at);
