
# Zeropy

Zeropy is a Flutter-based Parent application for managing connected devices through an authorized device-sharing system.

## Project Overview

Zeropy provides a centralized dashboard for device management, pairing, location sharing, notifications, and authorized remote streaming.

## Main Features

- Parent account authentication
- Device pairing and management
- Remote Camera
- Sound Around
- Live Screen
- Typed Text
- Live Location
- Interactive map
- Device notifications
- Streaming playback

## Technology Stack

### Frontend
- Flutter
- Dart
- Material Design

### Backend
- Cloudflare Workers
- Cloudflare D1
- Cloudflare R2

### Authentication and Notifications
- Firebase Authentication
- Firebase Cloud Messaging
- Firebase App Check

### Maps
- OpenStreetMap

### Streaming
- WebRTC
- HLS
- FFmpeg

## Repository Structure

```text
Zeropy/
├── .github/
├── android/
├── assets/
├── lib/
├── backend/
│   └── cloudflare/
├── docs/
│   ├── zeropy-dump/
│   └── streaming/
├── scripts/
├── test/
├── .env.example
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
└── LICENSE
```

## Streaming Architecture

### WebRTC
Used for low-latency interactive streaming.

### HLS
Used for segmented streaming and playback.

### FFmpeg
Used for media processing and HLS segment generation.

## Infrastructure Policy

The project prioritizes free and open-source technologies.

Primary infrastructure:
- Cloudflare
- Firebase

Free-tier limits, storage usage, bandwidth, and relay costs must be considered during development.

## Privacy and Security

- Device access must be authorized.
- Sensitive capture features must use appropriate Android permissions.
- Users must be informed when camera, microphone, screen, or location sharing is active.
- Authentication and API requests must be validated.
- No covert monitoring or unauthorized data collection.

## Development

The project is developed incrementally. Each source file is added and tested individually.

## License

To be determined.
