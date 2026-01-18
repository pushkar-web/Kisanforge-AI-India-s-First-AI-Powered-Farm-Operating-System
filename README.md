# 🌾 KisanForge AI

> **India's First AI-Powered Farm Operating System**  
> भारताची पहिली AI-आधारित शेती प्रणाली

[![Flutter](https://img.shields.io/badge/Flutter-3.24-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5-blue.svg)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 🎯 Overview

KisanForge AI is a production-ready Flutter application designed to empower **140M+ Indian farmers** with AI-driven farm management. Built with an **offline-first architecture**, **voice interface in 12 Indian languages**, and complete **soil-to-sale** workflow.

### Key Features

| Feature | Description |
|---------|-------------|
| 🔬 **Crop Doctor** | AI disease detection using phone camera (Gemini Vision) |
| 🎤 **Voice Commands** | Natural language farming assistance in 12 Indian languages |
| 📊 **Smart Dashboard** | Real-time farm metrics, yield tracking, cashflow |
| 🛒 **Market Mandi** | Direct crop selling with AI price predictions |
| 📅 **Daily Advisor** | Personalized farming tasks based on weather & crop stage |
| 💰 **Finance Hub** | Credit scoring, loan eligibility, govt. schemes |
| 📡 **Offline-First** | Full functionality without internet, syncs when connected |
| 🔌 **IoT Integration** | Bluetooth soil sensors for real-time data |

---

## 🏗️ Architecture

```
lib/
├── core/                    # Core infrastructure
│   ├── config/             # Environment configuration
│   ├── constants/          # App constants, routes, API endpoints
│   ├── di/                 # Dependency injection (Riverpod)
│   ├── router/             # GoRouter navigation
│   └── theme/              # Material 3 theming
├── data/
│   ├── local/              # Hive offline storage
│   ├── models/             # Data models with Hive adapters
│   └── remote/             # Dio API client
├── features/
│   ├── dashboard/          # Main farm dashboard
│   ├── crop_doctor/        # AI disease detection
│   ├── market/             # Marketplace & auctions
│   ├── advisor/            # Daily farming advice
│   └── finance/            # Credit & loans
├── services/
│   ├── ai/                 # Gemini Vision, Vertex AI, Voice
│   ├── bluetooth/          # Soil sensor integration
│   └── sync/               # Background sync manager
├── shared/
│   └── widgets/            # Reusable UI components
├── exports.dart            # Barrel exports
└── main.dart               # App entry point
```

---

## 🛠️ Tech Stack

### Frontend
- **Flutter 3.24** - Cross-platform UI
- **Riverpod** - State management
- **GoRouter** - Navigation
- **Hive** - Offline-first local storage
- **Material 3** - Modern UI components

### AI/ML
- **Google Gemini Vision** - Crop disease detection
- **Gemini Live API** - Voice conversations
- **Vertex AI** - Yield & price predictions

### Backend Integration
- **Firebase Auth** - Authentication
- **Firebase Cloud Messaging** - Push notifications
- **Dio** - HTTP client with interceptors
- **MongoDB Atlas** - Cloud database (via REST API)

### IoT
- **Flutter Blue Plus** - Bluetooth LE for soil sensors
- **WorkManager** - Background sync

---

## 🚀 Getting Started

### Prerequisites

- Flutter 3.24+
- Dart 3.5+
- Android Studio / VS Code
- Firebase project (for full features)
- Gemini API key

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-org/kisanforge_ai.git
   cd kisanforge_ai
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure environment**
   
   Create a `.env` file in the project root:
   ```env
   GEMINI_API_KEY=your_gemini_api_key
   API_BASE_URL=https://api.kisanforge.ai
   FIREBASE_PROJECT_ID=kisanforge-ai
   ```

4. **Run code generation** (for Hive adapters)
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 📱 Screens

### 🏠 Dashboard
- Farm overview with yield, cashflow, and health metrics
- Weather card with 7-day forecast
- Quick action grid for common tasks
- AI-generated daily tips

### 🩺 Crop Doctor
- Camera capture or gallery selection
- Real-time AI disease analysis
- Severity assessment with treatment plans
- Product recommendations with local availability

### 🛒 Market Mandi
- Browse and search crop listings
- Reverse auction system for buyers
- AI price predictions (7-day & 30-day)
- Nearby mandi price comparison

### 📋 Daily Advisor
- Priority task list with scheduling
- Irrigation recommendations with soil moisture
- Pest alerts based on weather conditions
- Market timing tips

### 💳 Finance Hub
- Kisan Credit Score (custom scoring model)
- Loan eligibility calculator
- EMI calculator
- Govt. scheme information (PM-KISAN, PMFBY, etc.)
- Insurance enrollment

---

## 🌐 Supported Languages

| Language | Code | Status |
|----------|------|--------|
| English | en | ✅ Full |
| Hindi | hi | ✅ Full |
| Marathi | mr | ✅ Full |
| Tamil | ta | ✅ Full |
| Telugu | te | ✅ Full |
| Kannada | kn | ✅ Full |
| Malayalam | ml | ✅ Full |
| Gujarati | gu | 🔄 Partial |
| Bengali | bn | 🔄 Partial |
| Punjabi | pa | 🔄 Partial |
| Odia | or | 🔄 Partial |
| Assamese | as | 🔄 Partial |

---

## 🔌 IoT Soil Sensors

KisanForge AI integrates with Bluetooth LE soil sensors for real-time data:

### Supported Readings
- Soil Moisture (%)
- Temperature (°C)
- pH Level
- NPK values (N, P, K in mg/kg)
- Electrical Conductivity (mS/cm)

### Compatible Sensors
- Custom KisanForge Sensor v1.0
- Generic BLE NPK sensors (with configuration)

---

## 📊 Offline Sync

The app uses a **queue-based sync system** for offline-first operation:

1. All data is stored locally in Hive
2. Changes are queued in `SyncItem` objects
3. Background sync runs every 5 minutes when online
4. Conflict resolution prioritizes server data with merge logic

---

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Integration tests
flutter test integration_test/
```

---

## 📦 Build

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

---

## 🗺️ Roadmap

### Phase 1 (MVP) - 8 Weeks ✅
- [x] Core infrastructure
- [x] Dashboard & metrics
- [x] Crop Doctor with AI
- [x] Market Mandi
- [x] Daily Advisor
- [x] Finance Hub

### Phase 2 - Next
- [ ] Complete localization for all 12 languages
- [ ] Weather API integration
- [ ] Push notifications
- [ ] Community forum
- [ ] Expert video consultations

### Phase 3 - Future
- [ ] Drone integration for field mapping
- [ ] Satellite imagery analysis
- [ ] Government data integration
- [ ] Export documentation automation

---

## 👥 Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

---

## 📄 License

This project is licensed under the MIT License - see [LICENSE](LICENSE) for details.

---

## 🙏 Acknowledgments

- Google AI for Gemini APIs
- Flutter team for the amazing framework
- Indian farmer communities for feedback and testing

---

<p align="center">
  <b>Built with ❤️ for Indian Farmers</b><br>
  <i>भारतीय शेतकऱ्यांसाठी प्रेमाने बनवले</i>
</p>
