# NurtureLens

**AI-Powered Infant Health Tracking — Powered by BabySense Agent**

<p align="center">
  <img src="Screenshots/app-icon.png" width="120" alt="NurtureLens App Icon">
</p>

NurtureLens is an iOS app that transforms the chaos of infant care into structured health data using **BabySense**, an empathetic AI pediatric assistant built on **Gemini 3**.

## Features

### Zero-Typing Data Entry
- **Diaper Analysis** — Snap a photo, get Bristol Scale classification + color analysis + hydration assessment
- **Bottle Volume** — AI estimates milk volume with human-in-the-loop correction slider
- **Baby Food Analysis** — Photograph meals for nutritional content and allergen detection
- **Body Assessment** — Skin rash detection, injury analysis with severity scoring
- **Temperature Reading** — Photo-based thermometer reading with fever alerts
- **Voice Notes** — Say "baby had 50ml at 8, changed diaper at 10" and BabySense creates multiple log entries
- **Medical Documents** — Photograph checkup reports for automatic data extraction

### Doctor-Ready Reports
- **Doctor Brief** — AI-generated summaries for pediatrician appointments
- **PDF Export** — Professional reports with patterns, concerns, and suggested questions
- **Growth Charts** — WHO percentile tracking with gender-aware data

### BabySense AI Agent
BabySense is the intelligence layer that makes NurtureLens work:
- **Multimodal Analysis** — Understands photos, voice, and documents
- **Age-Aware Context** — Tailors advice to baby's developmental stage
- **Safety-First** — Flags concerning symptoms with "Consult Doctor" warnings
- **Gender-Aware** — Uses correct pronouns throughout

## Tech Stack

- **SwiftUI** + **SwiftData** (iOS 17+)
- **Gemini 3 Flash Preview** — Fast multimodal analysis for photos and voice
- **Gemini 3 Pro Preview** — High-accuracy medical document OCR and complex analysis
- **AVFoundation** — Camera and audio capture
- **Swift Charts** — Growth visualization

## Architecture

```
NurtureLens/
├── Services/
│   └── GeminiService.swift    # BabySense AI — dual-model Gemini 3 integration
├── Models/
│   ├── FeedingLog.swift       # Feeding data model
│   ├── DiaperLog.swift        # Diaper analysis model
│   ├── TemperatureLog.swift   # Temperature tracking model
│   ├── MilestoneLog.swift     # Developmental milestone model
│   ├── BabyProfile.swift      # Baby context for AI
│   └── VoiceNote.swift        # Voice note transcriptions
└── Views/
    └── CaptureView.swift      # Main camera interface with .sheet(item:) pattern
```

## Getting Started

1. Clone the repository
2. Open in Xcode 15+
3. Set your Gemini API key as environment variable:
   ```
   GEMINI_API_KEY=your_api_key_here
   ```
4. Build and run on iOS 17+ device

## Gemini 3 Integration

NurtureLens showcases Gemini 3's multimodal capabilities with a **dual-model architecture**:

| Feature | Model | Usage |
|---------|-------|-------|
| Photo Classification | Flash | Auto-detect diaper, bottle, food, body, or document |
| Diaper Analysis | Flash | Bristol Scale + color + hydration assessment |
| Volume Estimation | Flash | Visual analysis of bottle markings |
| Baby Food Analysis | Flash | Nutritional content + allergen detection |
| Body Assessment | Flash | Skin/rash/injury analysis with severity |
| Temperature Reading | Flash | Thermometer photo → numeric reading |
| Voice Parsing | Flash | Multi-entry extraction from natural speech |
| Medical Document OCR | Pro | Extract measurements from health reports |
| Doctor Brief | Pro | Generate comprehensive health summaries |

### Key Technical Patterns
- **Nullable Result Types** — All AI analysis results use optional fields to gracefully handle Gemini 3's thinking model behavior (returns `null` for uncertain fields)
- **Identifiable Conformance** — Result structs conform to `Identifiable` with `CodingKeys` excluding `id` from JSON decoding
- **`.sheet(item:)` Pattern** — SwiftUI sheets driven by optional `Identifiable` items instead of boolean flags, preventing race conditions
- **Smart Image Compression** — Adaptive JPEG quality based on image size for optimal API performance

## Screenshots

<p align="center">
  <img src="Screenshots/timeline.png" width="200" alt="Timeline">
  <img src="Screenshots/capture.png" width="200" alt="Capture">
  <img src="Screenshots/doctor-brief.png" width="200" alt="Doctor Brief">
</p>

## Privacy

- **Local-First** — All data stored on device with SwiftData
- **No Cloud Sync** — Your baby's data never leaves your phone
- **No Account Required** — Start using immediately
- **Photos On-Device** — Camera captures stored locally only

## Medical Disclaimer

> BabySense is designed to help you track your baby's health patterns. It is NOT a substitute for professional medical advice, diagnosis, or treatment. Always consult your pediatrician for medical concerns.

## License

This project is licensed for **evaluation purposes only**. See [LICENSE](LICENSE) for details.

---

**Built for Gemini 3 Hackathon 2026**

*BabySense — Your AI Parenting Partner. No Typing Required.*
