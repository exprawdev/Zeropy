
-- Zeropy Child Google Profile Photo
-- Stores the Google profile photo URL for each paired Child device.

ALTER TABLE child_devices
ADD COLUMN photo_url TEXT;

CREATE INDEX IF NOT EXISTS idx_child_devices_photo_url
ON child_devices(photo_url);
