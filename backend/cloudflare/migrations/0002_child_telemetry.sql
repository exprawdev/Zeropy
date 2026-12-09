
-- Zeropy Child Device Telemetry
-- Stores the latest battery and location data from paired Child devices.

ALTER TABLE child_devices
ADD COLUMN battery_level INTEGER
CHECK (battery_level IS NULL OR battery_level BETWEEN 0 AND 100);

ALTER TABLE child_devices
ADD COLUMN battery_updated_at INTEGER;

ALTER TABLE child_devices
ADD COLUMN latitude REAL;

ALTER TABLE child_devices
ADD COLUMN longitude REAL;

ALTER TABLE child_devices
ADD COLUMN location_accuracy REAL;

ALTER TABLE child_devices
ADD COLUMN location_updated_at INTEGER;

CREATE INDEX IF NOT EXISTS idx_child_devices_location_updated
ON child_devices(location_updated_at);
