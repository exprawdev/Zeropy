
# Zeropy Cloudflare Backend

Backend services for the Zeropy Parent application.

## Infrastructure

- Cloudflare Workers
- Cloudflare D1
- Cloudflare R2
- Firebase Authentication

## Main Responsibilities

- Parent authentication
- Device pairing
- Child device management
- Live location
- Route history
- Authorized remote streaming
- Device status and notifications

## Database

The backend uses the existing Cloudflare D1 database:

- Database: `zeropy-db`
- Binding: `DB`

Do not create a replacement database or remove existing pairing tables.

## Security

- Validate Firebase authentication tokens.
- Verify device authorization.
- Protect all sensitive API endpoints.
- Never expose private credentials in source code.

## Development

Backend source code is maintained in this directory.
