
const FIREBASE_PROJECT_ID = "zeropy-dev";
const FIREBASE_JWKS_URL = "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com";

const MAX_CHILD_DEVICES = 4;
const MAX_PAIRING_ATTEMPTS = 10;
const RATE_WINDOW_SECONDS = 900;
const PERMANENT_EXPIRY = 9007199254740991;

const JSON_HEADERS = {
  "Content-Type": "application/json",
  "Cache-Control": "no-store"
};

let jwksCache = null;
let jwksCacheTime = 0;
let fcmAccessTokenCache = null;
let fcmAccessTokenExpiry = 0;

function response(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...JSON_HEADERS,
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, Authorization"
    }
  });
}

function error(message, status = 400) {
  return response({ success: false, message }, status);
}

function base64UrlDecode(value) {
  const normalized = value.replace(/-/g, "+").replace(/_/g, "/");
  const padded = normalized + "=".repeat((4 - normalized.length % 4) % 4);
  return Uint8Array.from(atob(padded), c => c.charCodeAt(0));
}

function base64UrlEncode(bytes) {
  let binary = "";

  for (const byte of bytes) {
    binary += String.fromCharCode(byte);
  }

  return btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/g, "");
}

function randomToken(bytes = 32) {
  return base64UrlEncode(crypto.getRandomValues(new Uint8Array(bytes)));
}

function randomPairingCode() {
  const data = crypto.getRandomValues(new Uint32Array(1));
  return String(data[0] % 1000000).padStart(6, "0");
}

async function sha256(value) {
  const digest = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(value)
  );

  return Array.from(new Uint8Array(digest))
    .map(x => x.toString(16).padStart(2, "0"))
    .join("");
}

async function hmac(value, secret) {
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const signature = await crypto.subtle.sign(
    "HMAC",
    key,
    new TextEncoder().encode(value)
  );

  return Array.from(new Uint8Array(signature))
    .map(x => x.toString(16).padStart(2, "0"))
    .join("");
}

/* Firebase Cloud Messaging HTTP v1 authentication. */
function encodeBase64UrlText(value) {
  return base64UrlEncode(new TextEncoder().encode(value));
}

function decodePemPrivateKey(pem) {
  const body = String(pem || "")
    .replace(/-----BEGIN PRIVATE KEY-----/g, "")
    .replace(/-----END PRIVATE KEY-----/g, "")
    .replace(/\s/g, "");

  if (!body) {
    throw new Error("FCM service account private key is missing.");
  }

  return Uint8Array.from(atob(body), c => c.charCodeAt(0));
}

async function getFcmAccessToken(env) {
  const now = Math.floor(Date.now() / 1000);

  if (
    fcmAccessTokenCache &&
    now < fcmAccessTokenExpiry - 60
  ) {
    return fcmAccessTokenCache;
  }

  if (!env.FCM_SERVICE_ACCOUNT_JSON) {
    throw new Error("FCM_SERVICE_ACCOUNT_JSON secret is missing.");
  }

  let account;

  try {
    account = JSON.parse(env.FCM_SERVICE_ACCOUNT_JSON);
  } catch {
    throw new Error("FCM service account secret is not valid JSON.");
  }

  if (
    !account.client_email ||
    !account.private_key ||
    !account.project_id
  ) {
    throw new Error("FCM service account JSON is incomplete.");
  }

  const tokenUri =
    account.token_uri || "https://oauth2.googleapis.com/token";

  const header = encodeBase64UrlText(JSON.stringify({
    alg: "RS256",
    typ: "JWT"
  }));

  const claims = encodeBase64UrlText(JSON.stringify({
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: tokenUri,
    iat: now,
    exp: now + 3600
  }));

  const unsignedToken = header + "." + claims;

  const privateKey = await crypto.subtle.importKey(
    "pkcs8",
    decodePemPrivateKey(account.private_key),
    {
      name: "RSASSA-PKCS1-v1_5",
      hash: "SHA-256"
    },
    false,
    ["sign"]
  );

  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    privateKey,
    new TextEncoder().encode(unsignedToken)
  );

  const assertion =
    unsignedToken + "." +
    base64UrlEncode(new Uint8Array(signature));

  const tokenResponse = await fetch(tokenUri, {
    method: "POST",
    headers: {
      "Content-Type": "application/x-www-form-urlencoded"
    },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion
    })
  });

  const tokenData = await tokenResponse.json();

  if (!tokenResponse.ok || !tokenData.access_token) {
    console.error(
      "FCM OAuth token request failed:",
      tokenData.error || tokenResponse.status
    );

    throw new Error(
      "Unable to authenticate with Firebase Cloud Messaging."
    );
  }

  fcmAccessTokenCache = tokenData.access_token;
  fcmAccessTokenExpiry =
    now + Number(tokenData.expires_in || 3600);

  return fcmAccessTokenCache;
}

async function sendRemoteCameraPush(env, child, sessionId, featureType = "remote_camera") {
  if (!child.fcm_token) {
    return {
      sent: false,
      reason: "FCM token is not registered."
    };
  }

  const serviceAccount = JSON.parse(
    env.FCM_SERVICE_ACCOUNT_JSON
  );

  const accessToken = await getFcmAccessToken(env);
  const projectId = serviceAccount.project_id;

  const result = await fetch(
    `https://fcm.googleapis.com/v1/projects/${encodeURIComponent(projectId)}/messages:send`,
    {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${accessToken}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        message: {
          token: child.fcm_token,
          data: {
            type: featureType === "live_screen" ? "live_screen_request" : featureType === "sound_around" ? "sound_around_request" : "remote_camera_request",
            session_id: sessionId,
            child_id: child.id,
            device_name: child.device_name || "Zerocy"
          },
          android: {
            priority: "HIGH",
            ttl: "3600s"
          }
        }
      })
    }
  );

  const resultData = await result.json().catch(() => ({}));

  if (!result.ok) {
    console.error(
      "FCM send failed:",
      result.status,
      resultData.error?.status || "unknown"
    );

    const details = resultData.error?.details || [];

    const invalidToken = details.some(item =>
      item.errorCode === "UNREGISTERED"
    );

    if (invalidToken) {
      await env.DB.prepare(
        "UPDATE child_devices SET fcm_token = NULL WHERE id = ?"
      ).bind(child.id).run();
    }

    return {
      sent: false,
      reason: "FCM delivery failed."
    };
  }

  return { sent: true };
}

function decodeEncryptionKey(value) {
  if (!value) {
    throw new Error("Encryption key is missing.");
  }

  if (/^[0-9a-fA-F]{64}$/.test(value)) {
    return Uint8Array.from(
      value.match(/.{2}/g),
      x => parseInt(x, 16)
    );
  }

  const decoded = base64UrlDecode(value);

  if (decoded.length !== 32) {
    throw new Error("Encryption key must contain 32 bytes.");
  }

  return decoded;
}

async function encryptCode(code, secret) {
  const key = await crypto.subtle.importKey(
    "raw",
    decodeEncryptionKey(secret),
    "AES-GCM",
    false,
    ["encrypt"]
  );

  const iv = crypto.getRandomValues(new Uint8Array(12));

  const encrypted = await crypto.subtle.encrypt(
    { name: "AES-GCM", iv },
    key,
    new TextEncoder().encode(code)
  );

  return `${base64UrlEncode(iv)}.${base64UrlEncode(new Uint8Array(encrypted))}`;
}

async function decryptCode(value, secret) {
  if (!value) {
    throw new Error("Pairing code cannot be recovered. Reset the code.");
  }

  const parts = value.split(".");

  if (parts.length !== 2) {
    throw new Error("Invalid encrypted pairing code.");
  }

  const key = await crypto.subtle.importKey(
    "raw",
    decodeEncryptionKey(secret),
    "AES-GCM",
    false,
    ["decrypt"]
  );

  const decrypted = await crypto.subtle.decrypt(
    {
      name: "AES-GCM",
      iv: base64UrlDecode(parts[0])
    },
    key,
    base64UrlDecode(parts[1])
  );

  return new TextDecoder().decode(decrypted);
}

async function getFirebaseKeys() {
  const now = Date.now();

  if (jwksCache && now - jwksCacheTime < 3600000) {
    return jwksCache;
  }

  const result = await fetch(FIREBASE_JWKS_URL);

  if (!result.ok) {
    throw new Error("Firebase key service unavailable.");
  }

  const data = await result.json();

  jwksCache = data.keys;
  jwksCacheTime = now;

  return jwksCache;
}

async function verifyFirebaseToken(request, env) {
  const header = request.headers.get("Authorization") || "";
  const match = header.match(/^Bearer\s+(.+)$/i);

  if (!match) {
    throw new Error("Authentication required.");
  }

  const parts = match[1].split(".");

  if (parts.length !== 3) {
    throw new Error("Invalid authentication token.");
  }

  const headerData = JSON.parse(
    new TextDecoder().decode(base64UrlDecode(parts[0]))
  );

  const claims = JSON.parse(
    new TextDecoder().decode(base64UrlDecode(parts[1]))
  );

  if (headerData.alg !== "RS256" || !headerData.kid) {
    throw new Error("Invalid token algorithm.");
  }

  const projectId = env.FIREBASE_PROJECT_ID || FIREBASE_PROJECT_ID;
  const now = Math.floor(Date.now() / 1000);

  if (claims.aud !== projectId) {
    throw new Error("Invalid token audience.");
  }

  if (claims.iss !== `https://securetoken.google.com/${projectId}`) {
    throw new Error("Invalid token issuer.");
  }

  if (
    !claims.sub ||
    typeof claims.sub !== "string" ||
    claims.sub.length > 128
  ) {
    throw new Error("Invalid user identity.");
  }

  if (!Number.isFinite(claims.exp) || claims.exp <= now) {
    throw new Error("Authentication token expired.");
  }

  if (!Number.isFinite(claims.iat) || claims.iat > now + 60) {
    throw new Error("Invalid token issue time.");
  }

  const keys = await getFirebaseKeys();
  const jwk = keys.find(item => item.kid === headerData.kid);

  if (!jwk) {
    throw new Error("Firebase signing key not found.");
  }

  const publicKey = await crypto.subtle.importKey(
    "jwk",
    jwk,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["verify"]
  );

  const valid = await crypto.subtle.verify(
    "RSASSA-PKCS1-v1_5",
    publicKey,
    base64UrlDecode(parts[2]),
    new TextEncoder().encode(`${parts[0]}.${parts[1]}`)
  );

  if (!valid) {
    throw new Error("Invalid authentication signature.");
  }

  return claims;
}

async function getParent(claims, env) {
  const id = crypto.randomUUID();

  await env.DB.prepare(
    `INSERT INTO parent_accounts
    (id, firebase_uid, email, display_name)
    VALUES (?, ?, ?, ?)
    ON CONFLICT(firebase_uid)
    DO UPDATE SET
    email = excluded.email,
    display_name = excluded.display_name`
  ).bind(
    id,
    claims.sub,
    claims.email || null,
    claims.name || null
  ).run();

  return await env.DB.prepare(
    `SELECT id, firebase_uid, email, display_name, created_at
    FROM parent_accounts
    WHERE firebase_uid = ?`
  ).bind(claims.sub).first();
}

async function getCodeHash(code, env) {
  return await hmac(code, env.PAIRING_CODE_PEPPER);
}

async function createPairingCode(parent, env) {
  const code = randomPairingCode();
  const codeHash = await getCodeHash(code, env);

  const encrypted = await encryptCode(
    code,
    env.PAIRING_CODE_ENCRYPTION_KEY
  );

  await env.DB.prepare(

    `INSERT INTO pairing_codes
    (id, parent_id, code_hash, code_encrypted)
    VALUES (?, ?, ?, ?)`
  ).bind(
    crypto.randomUUID(),
    parent.id,
    codeHash,
    encrypted
  ).run();

  return code;
}

async function getOrCreatePairingCode(parent, env) {
    const existing = await env.DB.prepare(
    `SELECT code_encrypted
    FROM pairing_codes
    WHERE parent_id = ?
    AND disabled_at IS NULL
    LIMIT 1`
  ).bind(parent.id).first();

  if (existing) {
    return await decryptCode(
      existing.code_encrypted,
      env.PAIRING_CODE_ENCRYPTION_KEY
    );
  }

  return await createPairingCode(parent, env);
}

async function resetPairingCode(parent, env) {
  const code = randomPairingCode();
  const codeHash = await getCodeHash(code, env);

  const encrypted = await encryptCode(
    code,
    env.PAIRING_CODE_ENCRYPTION_KEY
  );

  await env.DB.batch([
    env.DB.prepare(
      `UPDATE pairing_codes
      SET disabled_at = unixepoch()
      WHERE parent_id = ?
      AND disabled_at IS NULL`
    ).bind(parent.id),

    env.DB.prepare(
      `INSERT INTO pairing_codes
      (id, parent_id, code_hash, code_encrypted)
      VALUES (?, ?, ?, ?)`
    ).bind(
      crypto.randomUUID(),
      parent.id,
      codeHash,
      encrypted
    )
  ]);

  return code;
}

function getClientIp(request) {
  return request.headers.get("CF-Connecting-IP") || "unknown";
}

async function getIpHash(request, env) {
  return await hmac(
    getClientIp(request),
    env.PAIRING_CODE_PEPPER
  );
}

async function recordAttempt(env, ipHash, parentId = null, success = 0) {
  await env.DB.prepare(
    `INSERT INTO pairing_attempts
    (id, parent_id, ip_hash, success)
    VALUES (?, ?, ?, ?)`
  ).bind(
    crypto.randomUUID(),
    parentId,
    ipHash,
    success
  ).run();
}

async function checkRateLimit(env, ipHash) {
  const result = await env.DB.prepare(
    `SELECT COUNT(*) AS total
    FROM pairing_attempts
    WHERE ip_hash = ?
    AND attempted_at >= unixepoch() - ?`
  ).bind(
    ipHash,
    RATE_WINDOW_SECONDS
  ).first();

  return Number(result?.total || 0) < MAX_PAIRING_ATTEMPTS;
}

async function getBearerToken(request) {
  const header = request.headers.get("Authorization") || "";
  const match = header.match(/^Bearer\s+(.+)$/i);

  return match ? match[1] : null;
}

async function authenticateChild(request, env) {
  const token = await getBearerToken(request);

  if (!token) {
    throw new Error("Child session required.");
  }

  const tokenHash = await sha256(token);

  const session = await env.DB.prepare(
    `SELECT
      s.id AS session_id,
      s.child_id,
      c.parent_id,
      c.device_name,
      c.created_at AS child_created_at
    FROM device_sessions s
    JOIN child_devices c ON c.id = s.child_id
    WHERE s.session_token_hash = ?
    AND s.revoked_at IS NULL
    AND s.expires_at > ?
    AND c.revoked_at IS NULL`
  ).bind(
    tokenHash,
    Math.floor(Date.now() / 1000)
  ).first();

  if (!session) {
    throw new Error("Child session is invalid or revoked.");
  }

  return session;
}

/*
Required APK request:

Authorization: Bearer FIREBASE_ID_TOKEN

JSON:
{
  "pairing_code": "123456",
  "device_name": "OPPO CPH2359",
  "device_token": "OLD_DEVICE_TOKEN_OR_EMPTY"
}
*/

async function handlePairChild(request, env, claims) {
  let body;

  try {
    body = await request.json();
  } catch {
    return error("Invalid pairing request.");
  }

  const code = String(body.pairing_code || "").trim();
  const deviceName = String(body.device_name || "").trim();
  const oldDeviceToken = String(body.device_token || "").trim();

  if (!/^\d{6}$/.test(code)) {
    return error("Pairing code must contain 6 digits.");
  }

  if (!deviceName || deviceName.length > 100) {
    return error("Invalid device name.");
  }

  if (oldDeviceToken.length > 500) {
    return error("Invalid device token.");
  }

  const email = String(claims.email || "").trim().toLowerCase();
  const displayName = String(claims.name || "").trim();
  const firebaseUid = claims.sub;

  if (!email) {
    return error("Google account email is unavailable.", 401);
  }

  const ipHash = await getIpHash(request, env);

  if (!(await checkRateLimit(env, ipHash))) {
    return error("Too many pairing attempts. Try again later.", 429);
  }

  const codeHash = await getCodeHash(code, env);

  const pairing = await env.DB.prepare(
    `SELECT id, parent_id
    FROM pairing_codes
    WHERE code_hash = ?
    AND disabled_at IS NULL
    LIMIT 1`
  ).bind(codeHash).first();

  if (!pairing) {
    await recordAttempt(env, ipHash, null, 0);

    return error(
      "Pairing code is incorrect or has been reset.",
      401
    );
  }

  const otherParent = await env.DB.prepare(
    `SELECT id, parent_id
    FROM child_devices
    WHERE firebase_uid = ?
    AND revoked_at IS NULL
    AND parent_id != ?
    LIMIT 1`
  ).bind(
    firebaseUid,
    pairing.parent_id
  ).first();

  if (otherParent) {
    await recordAttempt(env, ipHash, pairing.parent_id, 0);

    return error(
      "This Google account is already registered under another Parent.",
      409
    );
  }

  let child = await env.DB.prepare(
    `SELECT id, parent_id, device_name
    FROM child_devices
    WHERE parent_id = ?
    AND firebase_uid = ?
    AND revoked_at IS NULL
    LIMIT 1`
  ).bind(
    pairing.parent_id,
    firebaseUid
  ).first();

  if (!child && oldDeviceToken) {
    const oldHash = await sha256(oldDeviceToken);

    child = await env.DB.prepare(
      `SELECT id, parent_id, device_name
      FROM child_devices
      WHERE parent_id = ?
      AND device_token_hash = ?
      AND revoked_at IS NULL
      LIMIT 1`
    ).bind(
      pairing.parent_id,
      oldHash
    ).first();
  }

  if (!child) {
    const count = await env.DB.prepare(
      `SELECT COUNT(*) AS total
      FROM child_devices
      WHERE parent_id = ?
      AND revoked_at IS NULL`
    ).bind(pairing.parent_id).first();

    if (Number(count?.total || 0) >= MAX_CHILD_DEVICES) {
      await recordAttempt(env, ipHash, pairing.parent_id, 0);

      return error(
        "This Parent already has 4 active Zerocy accounts.",
        409
      );
    }
  }

  const childId = child?.id || crypto.randomUUID();

  const deviceToken = randomToken(32);
  const sessionToken = randomToken(32);

  const deviceTokenHash = await sha256(deviceToken);
  const sessionTokenHash = await sha256(sessionToken);

  if (child) {
    await env.DB.prepare(
      `UPDATE child_devices
      SET
        firebase_uid = ?,
        email = ?,
        display_name = ?,
        device_name = ?,
        device_token_hash = ?,
        approved_at = unixepoch(),
        last_seen = unixepoch()
      WHERE id = ?
      AND parent_id = ?
      AND revoked_at IS NULL`
    ).bind(
      firebaseUid,
      email,
      displayName || null,
      deviceName,
      deviceTokenHash,
      childId,
      pairing.parent_id
    ).run();
  } else {
    try {
      await env.DB.prepare(
        `INSERT INTO child_devices
        (id, parent_id, device_name, device_token_hash, firebase_uid, email, display_name, last_seen)
        VALUES (?, ?, ?, ?, ?, ?, ?, unixepoch())`
      ).bind(
        childId,
        pairing.parent_id,
        deviceName,
        deviceTokenHash,
        firebaseUid,
        email,
        displayName || null
      ).run();
    } catch (err) {
      console.error(
        "CHILD INSERT ERROR:",
        err?.message || err
      );

      await recordAttempt(env, ipHash, pairing.parent_id, 0);

      return error(
        "Unable to register this Zerocy account. Check whether it is already registered.",
        409
      );
    }
  }

  await env.DB.batch([
    env.DB.prepare(
      `UPDATE device_sessions
      SET revoked_at = unixepoch()
      WHERE child_id = ?
      AND revoked_at IS NULL`
    ).bind(childId),

    env.DB.prepare(
      `INSERT INTO device_sessions
      (id, child_id, session_token_hash, expires_at)
      VALUES (?, ?, ?, ?)`
    ).bind(
      crypto.randomUUID(),
      childId,
      sessionTokenHash,
      PERMANENT_EXPIRY
    )
  ]);

  await recordAttempt(env, ipHash, pairing.parent_id, 1);

  return response({
    success: true,
    message: child
      ? "Existing Zerocy account connected."
      : "Zerocy account registered successfully.",
    reused_existing_account: Boolean(child),
    child: {
      id: childId,
      device_name: deviceName,
      parent_id: pairing.parent_id,
      firebase_uid: firebaseUid,
      email: email,
      display_name: displayName || null
    },
    device_token: deviceToken,
    session_token: sessionToken
  });
}

async function handleChildAuth(request, env) {
  const body = await request.json();
  const deviceToken = String(body.device_token || "");

  if (!deviceToken) {
    return error("Device token is required.", 401);
  }

  const deviceHash = await sha256(deviceToken);

  const child = await env.DB.prepare(
    `SELECT id, parent_id, device_name
    FROM child_devices
    WHERE device_token_hash = ?
    AND revoked_at IS NULL`
  ).bind(deviceHash).first();

  if (!child) {
    return error("Child device is revoked or not registered.", 401);
  }

  const sessionToken = randomToken(32);
  const sessionHash = await sha256(sessionToken);

  await env.DB.batch([
    env.DB.prepare(
      `UPDATE device_sessions
      SET revoked_at = unixepoch()
      WHERE child_id = ?
      AND revoked_at IS NULL`
    ).bind(child.id),

    env.DB.prepare(
      `INSERT INTO device_sessions
      (id, child_id, session_token_hash, expires_at)
      VALUES (?, ?, ?, ?)`
    ).bind(
      crypto.randomUUID(),
      child.id,
      sessionHash,
      PERMANENT_EXPIRY
    )
  ]);

  await env.DB.prepare(
    `UPDATE child_devices
    SET last_seen = unixepoch()
    WHERE id = ?
    AND revoked_at IS NULL`
  ).bind(child.id).run();

  return response({
    success: true,
    session_token: sessionToken,
    child: {
      id: child.id,
      parent_id: child.parent_id,
      device_name: child.device_name
    }
  });
}

async function handleChildMe(request, env) {
  const child = await authenticateChild(request, env);

  return response({
    success: true,
    child: {
      id: child.child_id,
      parent_id: child.parent_id,
      device_name: child.device_name
    }
  });
}

/* Register or refresh the FCM token for this authenticated Zerocy device. */
async function handleChildFcmToken(request, env) {
  let child;

  try {
    child = await authenticateChild(request, env);
  } catch {
    return error("Child session is invalid or revoked.", 401);
  }

  const body = await readJson(request);

  if (!body) {
    return error("Invalid FCM token request.");
  }

  const token = String(body.fcm_token || "").trim();

  if (!token || token.length > 4096) {
    return error("Invalid FCM registration token.");
  }

  await env.DB.prepare(
    `UPDATE child_devices
    SET
      fcm_token = ?,
      fcm_token_updated_at = unixepoch()
    WHERE id = ?
    AND revoked_at IS NULL`
  ).bind(
    token,
    child.child_id
  ).run();

  return response({
    success: true,
    message: "FCM token registered."
  });
}

/* Called periodically by Zerocy to indicate that the device is alive. */
async function handleChildHeartbeat(request, env) {
  let child;

  try {
    child = await authenticateChild(request, env);
  } catch {
    return error("Child session is invalid or revoked.", 401);
  }

  const now = Math.floor(Date.now() / 1000);

  const result = await env.DB.prepare(
    `UPDATE child_devices
    SET last_seen = ?
    WHERE id = ?
    AND revoked_at IS NULL`
  ).bind(
    now,
    child.child_id
  ).run();

  if (!result.success || result.meta?.changes === 0) {
    return error("Unable to update device heartbeat.", 404);
  }

  return response({
    success: true,
    message: "Heartbeat received.",
    last_seen: now
  });
}

async function handleChildTelemetry(request, env) {
  let child;

  try {
    child = await authenticateChild(request, env);
  } catch {
    return error("Child session is invalid or revoked.", 401);
  }

  let body;

  try {
    body = await request.json();
  } catch {
    return error("Invalid telemetry data.", 400);
  }

  const hasBattery = Object.prototype.hasOwnProperty.call(
    body,
    "battery_level"
  );

  const hasLatitude = Object.prototype.hasOwnProperty.call(
    body,
    "latitude"
  );

  const hasLongitude = Object.prototype.hasOwnProperty.call(
    body,
    "longitude"
  );

  const hasAccuracy = Object.prototype.hasOwnProperty.call(
    body,
    "location_accuracy"
  );

  const battery = hasBattery ? body.battery_level : null;
  const latitude = hasLatitude ? body.latitude : null;
  const longitude = hasLongitude ? body.longitude : null;
  const accuracy = hasAccuracy ? body.location_accuracy : null;

  if (
    hasBattery &&
    (!Number.isInteger(battery) || battery < 0 || battery > 100)
  ) {
    return error("Battery level must be an integer between 0 and 100.");
  }

  if (hasLatitude !== hasLongitude) {
    return error("Latitude and longitude must be sent together.");
  }

  if (
    hasLatitude &&
    (
      typeof latitude !== "number" ||
      typeof longitude !== "number" ||
      !Number.isFinite(latitude) ||
      !Number.isFinite(longitude) ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180
    )
  ) {
    return error("Invalid location coordinates.");
  }

  if (
    hasAccuracy &&
    (
      typeof accuracy !== "number" ||
      !Number.isFinite(accuracy) ||
      accuracy < 0
    )
  ) {
    return error("Invalid location accuracy.");
  }

  if (!hasBattery && !hasLatitude) {
    return error("No telemetry data was provided.");
  }

  const now = Math.floor(Date.now() / 1000);

  await env.DB.prepare(
    `UPDATE child_devices
    SET
      battery_level = CASE WHEN ? = 1 THEN ? ELSE battery_level END,
      battery_updated_at = CASE WHEN ? = 1 THEN ? ELSE battery_updated_at END,
      latitude = CASE WHEN ? = 1 THEN ? ELSE latitude END,
      longitude = CASE WHEN ? = 1 THEN ? ELSE longitude END,
      location_accuracy = CASE WHEN ? = 1 THEN ? ELSE location_accuracy END,
      location_updated_at = CASE WHEN ? = 1 THEN ? ELSE location_updated_at END
    WHERE id = ?
    AND revoked_at IS NULL`
  ).bind(
    hasBattery ? 1 : 0,
    battery,
    hasBattery ? 1 : 0,
    now,
    hasLatitude ? 1 : 0,
    latitude,
    hasLatitude ? 1 : 0,
    longitude,
    hasLatitude && hasAccuracy ? 1 : 0,
    accuracy,
    hasLatitude ? 1 : 0,
    now,
    child.child_id
  ).run();

  return response({
    success: true,
    message: "Telemetry received.",
    battery_updated: hasBattery,
    location_updated: hasLatitude,
    updated_at: now
  });
}

async function handleListChildren(claims, env) {
  const parent = await getParent(claims, env);

  const result = await env.DB.prepare(
    `SELECT
      c.id,
      c.device_name,
      c.email,
      c.display_name,
      c.firebase_uid,
      c.created_at,
      c.approved_at,
      c.last_seen,
      c.battery_level,
      c.battery_updated_at,
      c.latitude,
      c.longitude,
      c.location_accuracy,
      c.location_updated_at,
      CASE
        WHEN c.last_seen >= ? - 90
        AND EXISTS (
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
    Math.floor(Date.now() / 1000),
    parent.id,
    MAX_CHILD_DEVICES
  ).all();

  const children = (result.results || []).map(child => ({
    id: child.id,
    device_name: child.device_name,
    email: child.email,
    display_name: child.display_name,
    firebase_uid: child.firebase_uid,
    created_at: child.created_at,
    connected_at: child.approved_at || child.created_at,
    last_seen: child.last_seen,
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

async function handleRevokeChild(request, env, claims) {
  let body;

  try {
    body = await request.json();
  } catch {
    return error("Invalid revoke request.");
  }

  const childId = String(body.child_id || "").trim();

  if (!childId) {
    return error("Child ID is required.");
  }

  const parent = await getParent(claims, env);

  const child = await env.DB.prepare(
    `SELECT id
    FROM child_devices
    WHERE id = ?
    AND parent_id = ?
    AND revoked_at IS NULL`
  ).bind(
    childId,
    parent.id
  ).first();

  if (!child) {
    return error("Zerocy account not found.", 404);
  }

  await env.DB.batch([
    env.DB.prepare(
      `UPDATE child_devices
      SET revoked_at = unixepoch()
      WHERE id = ?
      AND parent_id = ?
      AND revoked_at IS NULL`
    ).bind(childId, parent.id),

    env.DB.prepare(
      `UPDATE device_sessions
      SET revoked_at = unixepoch()
      WHERE child_id = ?
      AND revoked_at IS NULL`
    ).bind(childId)
  ]);

  return response({
    success: true,
    message: "Zerocy account revoked successfully."
  });
}

/* Read JSON safely with a maximum request size. */
async function readJson(request) {
  try {
    const text = await request.text();

    if (!text || text.length > 65536) {
      return null;
    }

    return JSON.parse(text);
  } catch {
    return null;
  }
}

async function getRemoteCameraSession(sessionId, env) {
  return await env.DB.prepare(
    `SELECT
      id,
      child_id,
      parent_id,
      status,
      requested_by,
      feature_type,
      created_at,
      updated_at,
      expires_at,
      ended_at
    FROM remote_camera_sessions
    WHERE id = ?
    LIMIT 1`
  ).bind(sessionId).first();
}

async function requireParentRemoteSession(sessionId, parent, env, featureType = "remote_camera") {
  const session = await getRemoteCameraSession(sessionId, env);

  if (!session || session.parent_id !== parent.id || session.feature_type !== featureType) {
    return null;
  }

  return session;
}

async function requireChildRemoteSession(sessionId, child, env, featureType = "remote_camera") {
  const session = await getRemoteCameraSession(sessionId, env);

  if (!session || session.child_id !== child.child_id || session.feature_type !== featureType) {
    return null;
  }

  return session;
}

/* Parent creates a camera or Live Screen request. */
async function handleParentCameraRequest(request, env, claims, featureType = "remote_camera") {
  const body = await readJson(request);

  if (!body) {
    return error("Invalid feature request.");
  }

  if (!["remote_camera", "live_screen", "sound_around"].includes(featureType)) {
    return error("Unsupported feature type.");
  }

  const childId = String(body.child_id || "").trim();

  if (!childId) {
    return error("Child ID is required.");
  }

  const parent = await getParent(claims, env);

  const child = await env.DB.prepare(
    `SELECT id, device_name, fcm_token
    FROM child_devices
    WHERE id = ?
    AND parent_id = ?
    AND revoked_at IS NULL`
  ).bind(
    childId,
    parent.id
  ).first();

  if (!child) {
    return error("Zerocy device not found.", 404);
  }

  const now = Math.floor(Date.now() / 1000);

  const existing = await env.DB.prepare(
    `SELECT id, status, expires_at
    FROM remote_camera_sessions
    WHERE child_id = ?
    AND parent_id = ?
    AND feature_type = ?
    AND status IN ('requested', 'accepted')
    AND expires_at > ?
    LIMIT 1`
  ).bind(
    childId,
    parent.id,
    featureType,
    now
  ).first();

  if (existing) {
    let pushResult = {
      sent: false,
      reason: "Push not attempted."
    };

    try {
      if (existing.status === "requested") {
        pushResult = await sendRemoteCameraPush(
          env,
          child,
          existing.id,
          featureType
        );
      }
    } catch (pushError) {
      console.error(
        "Remote Camera push notification error:",
        pushError?.message || pushError
      );

      pushResult = {
        sent: false,
        reason: "Push notification could not be sent."
      };
    }

    return response({
      success: true,
      message: "An active feature session already exists.",
      notification_sent: pushResult.sent,
      session: existing
    });
  }

  const sessionId = crypto.randomUUID();
  const expiresAt = now + 3600;

  await env.DB.prepare(
    `INSERT INTO remote_camera_sessions
    (id, child_id, parent_id, status, requested_by, expires_at, feature_type)
    VALUES (?, ?, ?, 'requested', 'parent', ?, ?)`
  ).bind(
    sessionId,
    childId,
    parent.id,
    expiresAt,
    featureType
  ).run();

  let pushResult = {
    sent: false,
    reason: "Push not attempted."
  };

  try {
    pushResult = await sendRemoteCameraPush(
      env,
      child,
      sessionId,
      featureType
    );
  } catch (pushError) {
    console.error(
      "Remote Camera push notification error:",
      pushError?.message || pushError
    );

    pushResult = {
      sent: false,
      reason: "Push notification could not be sent."
    };
  }

  return response({
    success: true,
    message: `${featureType === "live_screen" ? "Live Screen" : featureType === "sound_around" ? "Sound Around" : "Remote Camera"} request created. Zerocy will attempt to start only when Android permits it.`,
    notification_sent: pushResult.sent,
    session: {
      id: sessionId,
      child_id: childId,
      device_name: child.device_name,
      status: "requested",
      feature_type: featureType,
      expires_at: expiresAt
    }
  });
}

/* Child retrieves pending requests for one feature only. */
async function handleChildCameraPending(request, env, featureType = "remote_camera") {
  let child;

  try {
    child = await authenticateChild(request, env);
  } catch {
    return error("Child session is invalid or revoked.", 401);
  }

  const now = Math.floor(Date.now() / 1000);

  const result = await env.DB.prepare(
    `SELECT
      id,
      child_id,
      parent_id,
      status,
      requested_by,
      feature_type,
      created_at,
      expires_at
    FROM remote_camera_sessions
    WHERE child_id = ?
    AND feature_type = ?
    AND status = 'requested'
    AND expires_at > ?
    ORDER BY created_at DESC
    LIMIT 10`
  ).bind(
    child.child_id,
    featureType,
    now
  ).all();

  return response({
    success: true,
    requests: result.results || []
  });
}

/* Legacy response endpoint retained for API compatibility. */
async function handleChildCameraRespond(request, env, featureType = "remote_camera") {
  let child;

  try {
    child = await authenticateChild(request, env);
  } catch {
    return error("Child session is invalid or revoked.", 401);
  }

  const body = await readJson(request);

  if (!body) {
    return error("Invalid feature response.");
  }

  const sessionId = String(body.session_id || "").trim();
  const action = String(body.action || "").trim().toLowerCase();

  if (!sessionId) {
    return error("Session ID is required.");
  }

  if (action !== "accept" && action !== "reject") {
    return error("Action must be accept or reject.");
  }

  const session = await requireChildRemoteSession(
    sessionId,
    child,
    env,
    featureType
  );

  if (!session) {
    return error("Feature session not found.", 404);
  }

  if (session.status !== "requested") {
    return error("This feature request is no longer pending.", 409);
  }

  const now = Math.floor(Date.now() / 1000);

  if (session.expires_at <= now) {
    await env.DB.prepare(
      `UPDATE remote_camera_sessions
      SET status = 'expired',
      updated_at = unixepoch()
      WHERE id = ?
      AND status = 'requested'`
    ).bind(sessionId).run();

    return error("Feature request has expired.", 410);
  }

  const newStatus = action === "accept" ? "accepted" : "rejected";

  await env.DB.prepare(
    `UPDATE remote_camera_sessions
    SET status = ?,
    updated_at = unixepoch(),
    ended_at = CASE
      WHEN ? = 'rejected' THEN unixepoch()
      ELSE ended_at
    END
    WHERE id = ?
    AND child_id = ?
    AND feature_type = ?
    AND status = 'requested'`
  ).bind(
    newStatus,
    newStatus,
    sessionId,
    child.child_id,
    featureType
  ).run();

  return response({
    success: true,
    message: action === "accept"
      ? "Feature request accepted."
      : "Feature request rejected.",
    session_id: sessionId,
    feature_type: featureType,
    status: newStatus
  });
}

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization"
};

async function handleRemoteCameraSignal(
  request,
  env,
  role,
  identity,
  featureType = "remote_camera"
) {
  const body = await readJson(request);

  if (!body) return error("Invalid signal request.");

  const sessionId = String(body.session_id || "").trim();
  const messageType = String(body.message_type || "").trim();
  const payload = body.payload ?? {};

  if (!sessionId) return error("Session ID is required.");

  if (!["offer", "answer", "ice", "end"].includes(messageType)) {
    return error("Invalid signal type.");
  }

  const session = await getRemoteCameraSession(sessionId, env);

  if (!session || session.feature_type !== featureType) {
    return error("Feature session not found.", 404);
  }

  const ownerId = role === "parent"
    ? session.parent_id === identity.id
    : session.child_id === identity.child_id;

  if (!ownerId) return error("Session access denied.", 403);

  if (!["requested", "accepted"].includes(session.status)) {
    return error("Feature session is not active.", 409);
  }

  const serializedPayload = JSON.stringify(payload);

  if (serializedPayload.length > 65536) {
    return error("Signal payload is too large.", 413);
  }

  const signalId = crypto.randomUUID();

  await env.DB.prepare(
    `INSERT INTO remote_camera_signals
    (id, session_id, sender_role, message_type, payload)
    VALUES (?, ?, ?, ?, ?)`
  ).bind(
    signalId,
    sessionId,
    role,
    messageType,
    serializedPayload
  ).run();

  if (messageType === "end") {
    await env.DB.prepare(
      `UPDATE remote_camera_sessions
      SET status = 'ended',
      ended_at = unixepoch(),
      updated_at = unixepoch()
      WHERE id = ?
      AND feature_type = ?`
    ).bind(sessionId, featureType).run();
  }

  return response({
    success: true,
    signal_id: signalId,
    feature_type: featureType
  });
}

async function handleRemoteCameraSignals(
  request,
  env,
  role,
  identity,
  featureType = "remote_camera"
) {
  const url = new URL(request.url);
  const sessionId = url.searchParams.get("session_id");
  const after = Number(url.searchParams.get("after") || 0);

  if (!sessionId) return error("Session ID is required.");

  const session = await getRemoteCameraSession(sessionId, env);

  if (!session || session.feature_type !== featureType) {
    return error("Feature session not found.", 404);
  }

  const ownerId = role === "parent"
    ? session.parent_id === identity.id
    : session.child_id === identity.child_id;

  if (!ownerId) return error("Session access denied.", 403);

  const result = await env.DB.prepare(
    `SELECT id, sender_role, message_type, payload, created_at
    FROM remote_camera_signals
    WHERE session_id = ?
    AND created_at >= ?
    ORDER BY created_at ASC
    LIMIT 100`
  ).bind(
    sessionId,
    Number.isFinite(after) ? after : 0
  ).all();

  return response({
    success: true,
    feature_type: featureType,
    signals: (result.results || []).map(item => ({
      ...item,
      payload: JSON.parse(item.payload)
    }))
  });
}

async function handleRemoteCameraControl(request, env, claims) {
  const body = await readJson(request);

  if (!body) return error("Invalid camera control request.");

  const sessionId = String(body.session_id || "").trim();
  const controlType = String(body.control_type || "").trim();

  if (!sessionId) return error("Session ID is required.");

  if (!["switch_camera", "audio_mute", "audio_unmute"].includes(controlType)) {
    return error("Invalid control type.");
  }

  const parent = await getParent(claims, env);
  const session = await getRemoteCameraSession(sessionId, env);

  if (
    !session ||
    session.parent_id !== parent.id ||
    session.feature_type !== "remote_camera"
  ) {
    return error("Remote Camera session not found.", 404);
  }

  if (!["requested", "accepted"].includes(session.status)) {
    return error("Remote Camera session is not active.", 409);
  }

  const controlId = crypto.randomUUID();

  await env.DB.prepare(
    `INSERT INTO remote_camera_controls
    (id, session_id, sender_role, control_type, payload)
    VALUES (?, ?, 'parent', ?, ?)`
  ).bind(
    controlId,
    sessionId,
    controlType,
    JSON.stringify(body.payload ?? {})
  ).run();

  return response({ success: true, control_id: controlId });
}

async function handleRemoteCameraControls(request, env, child) {
  const url = new URL(request.url);
  const sessionId = url.searchParams.get("session_id");
  const after = Number(url.searchParams.get("after") || 0);

  if (!sessionId) return error("Session ID is required.");

  const session = await getRemoteCameraSession(sessionId, env);

  if (
    !session ||
    session.child_id !== child.child_id ||
    session.feature_type !== "remote_camera"
  ) {
    return error("Remote Camera session not found.", 404);
  }

  if (!["requested", "accepted"].includes(session.status)) {
    return response({ success: true, controls: [] });
  }

  const result = await env.DB.prepare(
    `SELECT id, sender_role, control_type, payload, created_at
    FROM remote_camera_controls
    WHERE session_id = ?
    AND created_at >= ?
    ORDER BY created_at ASC
    LIMIT 100`
  ).bind(
    sessionId,
    Number.isFinite(after) ? after : 0
  ).all();

  return response({
    success: true,
    controls: (result.results || []).map(item => ({
      ...item,
      payload: JSON.parse(item.payload)
    }))
  });
}

async function handleRemoteCameraEnd(
  request,
  env,
  role,
  identity,
  featureType = "remote_camera"
) {
  const body = await readJson(request);

  if (!body) return error("Invalid end request.");

  const sessionId = String(body.session_id || "").trim();

  if (!sessionId) return error("Session ID is required.");

  const session = await getRemoteCameraSession(sessionId, env);

  if (!session || session.feature_type !== featureType) {
    return error("Feature session not found.", 404);
  }

  const ownerId = role === "parent"
    ? session.parent_id === identity.id
    : session.child_id === identity.child_id;

  if (!ownerId) return error("Session access denied.", 403);

  await env.DB.prepare(
    `UPDATE remote_camera_sessions
    SET status = 'ended',
    ended_at = unixepoch(),
    updated_at = unixepoch()
    WHERE id = ?
    AND feature_type = ?
    AND status IN ('requested', 'accepted')`
  ).bind(sessionId, featureType).run();

  return response({
    success: true,
    message: "Feature session ended.",
    feature_type: featureType
  });
}

async function handleParentPairingCode(env, claims, reset = false) {
  const parent = await getParent(claims, env);

  const code = reset
    ? await resetPairingCode(parent, env)
    : await getOrCreatePairingCode(parent, env);

  return response({
    success: true,
    pairing_code: code,
    permanent: true,
    max_devices: MAX_CHILD_DEVICES
  });
}

async function handleParentSync(claims, env) {
  return await handleListChildren(claims, env);
}

async function routeRequest(request, env) {
  const url = new URL(request.url);
  const path = url.pathname;
  const method = request.method;

  if (method === "OPTIONS") {
    return new Response(null, {
      status: 204,
      headers: CORS_HEADERS
    });
  }

  if (method === "GET" && (path === "/" || path === "/health")) {
    try {
      await env.DB.prepare("SELECT 1").first();

      return response({
        success: true,
        service: "zeropy-api",
        database: "connected"
      });
    } catch {
      return response({
        success: false,
        service: "zeropy-api",
        database: "disconnected"
      }, 503);
    }
  }

  if (method === "POST" && path === "/api/child/pair") {
    const claims = await verifyFirebaseToken(request, env);
    return handlePairChild(request, env, claims);
  }

  if (method === "POST" && path === "/api/child/auth") {
    return handleChildAuth(request, env);
  }

  if (method === "GET" && path === "/api/child/me") {
    return handleChildMe(request, env);
  }

  if (method === "POST" && path === "/api/child/fcm-token") {
    return handleChildFcmToken(request, env);
  }

  if (method === "POST" && path === "/api/child/heartbeat") {
    return handleChildHeartbeat(request, env);
  }

  if (method === "POST" && path === "/api/child/telemetry") {
    return handleChildTelemetry(request, env);
  }

  if (path.startsWith("/api/child/remote-camera/")) {
    const child = await authenticateChild(request, env);

    if (method === "GET" && path === "/api/child/remote-camera/pending") {
      return handleChildCameraPending(request, env);
    }

    if (method === "POST" && path === "/api/child/remote-camera/respond") {
      return handleChildCameraRespond(request, env);
    }

    if (method === "POST" && path === "/api/child/remote-camera/signal") {
      return handleRemoteCameraSignal(request, env, "child", child);
    }

    if (method === "GET" && path === "/api/child/remote-camera/signals") {
      return handleRemoteCameraSignals(request, env, "child", child);
    }

    if (method === "GET" && path === "/api/child/remote-camera/controls") {
      return handleRemoteCameraControls(request, env, child);
    }

    if (method === "POST" && path === "/api/child/remote-camera/end") {
      return handleRemoteCameraEnd(request, env, "child", child);
    }

    return error("Route not found.", 404);
  }

  if (path.startsWith("/api/child/sound-around/")) {
    const child = await authenticateChild(request, env);

    if (method === "GET" && path === "/api/child/sound-around/pending") {
      return handleChildCameraPending(request, env, "sound_around");
    }

    if (method === "POST" && path === "/api/child/sound-around/respond") {
      return handleChildCameraRespond(request, env, "sound_around");
    }

    if (method === "POST" && path === "/api/child/sound-around/signal") {
      return handleRemoteCameraSignal(
        request, env, "child", child, "sound_around"
      );
    }

    if (method === "GET" && path === "/api/child/sound-around/signals") {
      return handleRemoteCameraSignals(
        request, env, "child", child, "sound_around"
      );
    }

    if (method === "POST" && path === "/api/child/sound-around/end") {
      return handleRemoteCameraEnd(
        request, env, "child", child, "sound_around"
      );
    }

    return error("Route not found.", 404);
  }

  if (path.startsWith("/api/child/live-screen/")) {
    const child = await authenticateChild(request, env);

    if (method === "GET" && path === "/api/child/live-screen/pending") {
      return handleChildCameraPending(request, env, "live_screen");
    }

    if (method === "POST" && path === "/api/child/live-screen/respond") {
      return handleChildCameraRespond(request, env, "live_screen");
    }

    if (method === "POST" && path === "/api/child/live-screen/signal") {
      return handleRemoteCameraSignal(
        request, env, "child", child, "live_screen"
      );
    }

    if (method === "GET" && path === "/api/child/live-screen/signals") {
      return handleRemoteCameraSignals(
        request, env, "child", child, "live_screen"
      );
    }

    if (method === "POST" && path === "/api/child/live-screen/end") {
      return handleRemoteCameraEnd(
        request, env, "child", child, "live_screen"
      );
    }

    return error("Route not found.", 404);
  }

  const claims = await verifyFirebaseToken(request, env);

  if (method === "GET" && path === "/api/parent/children") {
    return handleListChildren(claims, env);
  }

  if (method === "POST" && path === "/api/parent/remote-camera/request") {
    return handleParentCameraRequest(request, env, claims);
  }

  if (method === "POST" && path === "/api/parent/remote-camera/signal") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraSignal(request, env, "parent", parent);
  }

  if (method === "GET" && path === "/api/parent/remote-camera/signals") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraSignals(request, env, "parent", parent);
  }

  if (method === "POST" && path === "/api/parent/remote-camera/control") {
    return handleRemoteCameraControl(request, env, claims);
  }

  if (method === "POST" && path === "/api/parent/remote-camera/end") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraEnd(request, env, "parent", parent);
  }

  if (method === "POST" && path === "/api/parent/live-screen/request") {
    return handleParentCameraRequest(
      request, env, claims, "live_screen"
    );
  }

  if (method === "POST" && path === "/api/parent/live-screen/signal") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraSignal(
      request, env, "parent", parent, "live_screen"
    );
  }

  if (method === "GET" && path === "/api/parent/live-screen/signals") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraSignals(
      request, env, "parent", parent, "live_screen"
    );
  }

  if (method === "POST" && path === "/api/parent/live-screen/end") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraEnd(
      request, env, "parent", parent, "live_screen"
    );
  }

  if (method === "POST" && path === "/api/parent/sound-around/request") {
    return handleParentCameraRequest(
      request, env, claims, "sound_around"
    );
  }

  if (method === "POST" && path === "/api/parent/sound-around/signal") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraSignal(
      request, env, "parent", parent, "sound_around"
    );
  }

  if (method === "GET" && path === "/api/parent/sound-around/signals") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraSignals(
      request, env, "parent", parent, "sound_around"
    );
  }

  if (method === "POST" && path === "/api/parent/sound-around/end") {
    const parent = await getParent(claims, env);
    return handleRemoteCameraEnd(
      request, env, "parent", parent, "sound_around"
    );
  }

  if (method === "POST" && path === "/api/parent/sync") {
    return handleParentSync(claims, env);
  }

  if (method === "POST" && path === "/api/parent/pairing-code") {
    return handleParentPairingCode(env, claims, false);
  }

  if (method === "POST" && path === "/api/parent/pairing-code/reset") {
    return handleParentPairingCode(env, claims, true);
  }

  if (method === "POST" && path === "/api/parent/child/revoke") {
    return handleRevokeChild(request, env, claims);
  }

  return error("Route not found.", 404);
}

export default {
  async fetch(request, env) {
    try {
      if (!env.DB) {
        return error("D1 database binding DB is missing.", 500);
      }

      if (!env.PAIRING_CODE_PEPPER || !env.PAIRING_CODE_ENCRYPTION_KEY) {
        return error("Worker secrets are not configured.", 500);
      }

      return await routeRequest(request, env);
    } catch (err) {
      console.error("Zeropy API error:", {
        message: err?.message,
        stack: err?.stack,
        url: request.url,
        method: request.method
      });

      return error(err?.message || "Internal server error.", 500);
    }
  }
};
