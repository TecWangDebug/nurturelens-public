# NurtureLens

**AI-Powered Infant Health Tracking — Powered by BabySense Agent**

<p align="center">
  <img src="Screenshots/app-icon.png" width="120" alt="NurtureLens App Icon">
</p>

NurtureLens is an iOS app that transforms the chaos of infant care into structured health data using **BabySense**, an empathetic AI pediatric assistant built on **Gemini 3**.

## Features

### Zero-Typing Data Entry
- **Diaper Analysis** — Snap a photo, get Bristol Scale classification + color analysis
- **Bottle Volume** — AI estimates milk volume with human-in-the-loop correction slider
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
- **Gemini 3 Flash** — Fast analysis for photos
- **Gemini 2.5 Pro** — High-accuracy medical document OCR
- **AVFoundation** — Camera and audio capture
- **Swift Charts** — Growth visualization

## Architecture

```
NurtureLens/
├── Services/
│   └── GeminiService.swift    # BabySense AI integration
├── Models/
│   ├── FeedingLog.swift       # Feeding data model
│   ├── DiaperLog.swift        # Diaper analysis model
│   ├── BabyProfile.swift      # Baby context for AI
│   └── VoiceNote.swift        # Voice note transcriptions
└── Views/
    └── CaptureView.swift      # Main camera interface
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

NurtureLens showcases Gemini 3's capabilities:

| Feature | Gemini Usage |
|---------|--------------|
| Photo Classification | Auto-detect diaper, bottle, or document |
| Diaper Analysis | Bristol Scale + color classification |
| Volume Estimation | Visual analysis of bottle markings |
| Voice Parsing | Multi-entry extraction from natural speech |
| Document OCR | Extract measurements from health reports |
| Summarization | Generate doctor-ready health briefs |

## Screenshots

<p align="center">
  <img src="Screenshots/timeline.png" width="200" alt="Timeline">
  <img src="Screenshots/capture.png" width="200" alt="Capture">
  <img src="Screenshots/doctor-brief.png" width="200" alt="Doctor Brief">
</p>

## Privacy

- **Local-First** — All data stored on device
- **No Cloud Sync** — Your baby's data never leaves your phone
- **No Account Required** — Start using immediately

## Medical Disclaimer

> BabySense is designed to help you track your baby's health patterns. It is NOT a substitute for professional medical advice, diagnosis, or treatment. Always consult your pediatrician for medical concerns.

## License

This project is licensed for **evaluation purposes only**. See [LICENSE](LICENSE) for details.

---

**Built for Gemini 3 Hackathon 2026**

*BabySense — Your AI Parenting Partner. No Typing Required.*
