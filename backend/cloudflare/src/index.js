
async function handleListChildren(claims, env) {
const parent = await getParent(claims, env);

const result = await env.DB.prepare(
`SELECT
c.id,
c.device_name,
c.email,
c.display_name,
c.created_at,
c.approved_at,
c.battery_level,
c.battery_updated_at,
c.latitude,
c.longitude,
c.location_accuracy,
c.location_updated_at,
CASE
WHEN EXISTS (
SELECT 1
FROM device_sessions s
WHERE s.child_id = c.id
AND s.revoked_at IS NULL
AND s.expires_at > ?
)
THEN 'online'
ELSE 'offline'
END AS status
FROM child_devices c
WHERE c.parent_id = ?
AND c.revoked_at IS NULL
ORDER BY c.created_at DESC
LIMIT ?`
).bind(
Math.floor(Date.now() / 1000),
parent.id,
MAX_CHILD_DEVICES
).all();

const children = (result.results || []).map(child => ({
id: child.id,
device_name: child.device_name,
email: child.email,
display_name: child.display_name,
created_at: child.created_at,
connected_at: child.approved_at || child.created_at,
status: child.status,
battery_level: child.battery_level,
battery_updated_at: child.battery_updated_at,
latitude: child.latitude,
longitude: child.longitude,
location_accuracy: child.location_accuracy,
location_updated_at: child.location_updated_at
}));

return response({
success: true,
count: children.length,
max_devices: MAX_CHILD_DEVICES,
children
});
}
