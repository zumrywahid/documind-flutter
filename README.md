# DocuMind Flutter

Mobile client for the DocuMind AI Document Intelligence platform. Scan, organize, search, and chat with your documents — all from your phone.

## Screenshots

<p align="center">
  <img src="screenshot/home.png" width="200" />
  <img src="screenshot/documents.png" width="200" />
  <img src="screenshot/scanner.png" width="200" />
  <img src="screenshot/chat.png" width="200" />
</p>

| Home | Documents | Scanner | Chat |
|:----:|:---------:|:-------:|:----:|
| Dashboard with stats and quick actions | Document list with status | Camera, gallery, and file upload | AI chat with your documents |

## Features

- **Document Library** — Browse, upload, and manage documents with status tracking
- **Semantic Search** — Find information by meaning across all documents
- **AI Chat** — Ask questions and get answers backed by your uploaded files
- **Document Scanner** — Capture documents with camera, gallery, or file picker
- **Dashboard** — Overview of document stats, recent uploads, and quick actions

## Tech Stack

- **Flutter 3.x** with Material 3 design
- **GetX** for state management, routing, and dependency injection
- **Domain Driven Architecture** with feature-based folder structure
- **HTTP** client connecting to the DocuMind Go backend API

## Project Structure

```
lib/
├── core/
│   ├── network/          # API client and models
│   ├── routes/           # App navigation routes
│   ├── theme/            # Light and dark theme config
│   └── widgets/          # Shared UI components
├── features/
│   ├── home/             # Dashboard with stats and quick actions
│   ├── documents/        # Document list, detail, and upload
│   ├── search/           # Semantic search interface
│   ├── chat/             # AI chat with source citations
│   └── scanner/          # Camera/file document capture
└── main.dart
```

## Getting Started

### Prerequisites

- Flutter SDK 3.x+
- DocuMind Go backend running on `localhost:8080`

### Run

```bash
flutter pub get
flutter run
```

### Configuration

The API base URL defaults to `http://localhost:8080`. Update it in `main.dart` if your backend runs elsewhere.

## Related Repos

- [documind-go](../documind-go) — Go backend API
- [documind-nextjs](../documind-nextjs) — Next.js web frontend
