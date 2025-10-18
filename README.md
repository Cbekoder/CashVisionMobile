# CashVision - Banknote Recognition App (API Mode)# cashvision



A Flutter-based mobile application for recognizing Uzbek banknotes using a remote API. Users capture images of banknotes, which are sent to an API for recognition, and receive audio and visual feedback.A new Flutter project.


## Features

- 📸 **Camera Integration** - Capture high-quality images of banknotes
- 🌐 **API-Based Recognition** - Send images to remote server for processing
- 🔊 **Text-to-Speech** - Audio feedback in multiple languages (English/Uzbek)
- 📳 **Haptic Feedback** - Vibration patterns for different states
- 🌍 **Multi-language Support** - English and Uzbek interface
- ♿ **Accessibility** - Designed for visually impaired users

## Supported Denominations

- 5,000 UZS
- 10,000 UZS
- 20,000 UZS
- 50,000 UZS

## Architecture

The app follows the BLoC (Business Logic Component) pattern for state management:

```
lib/
├── bloc/
│   ├── scan/          # Image capture and API communication logic
│   └── settings/      # App settings management
├── models/            # Data models (BanknoteResult, AppSettings)
├── screens/           # UI screens (Home, Settings)
├── services/          # Service layer
│   ├── api_service.dart        # HTTP API communication
│   ├── camera_service.dart     # Camera operations
│   ├── tts_service.dart        # Text-to-speech
│   ├── vibration_service.dart  # Haptic feedback
│   └── settings_service.dart   # Persistent settings
└── utils/             # Constants and extensions
```

## API Integration

### Endpoint
```
POST http://172.20.10.8:8000/recognize/
```

### Request Format
- Method: `POST`
- Content-Type: `multipart/form-data`
- Body: Image file (PNG format)

### Response Format
Plain text response:
- `5000_Sum`
- `10000_Sum`
- `20000_Sum`
- `50000_Sum`

### Example cURL Request
```bash
curl -X 'POST' \
  'http://172.20.10.8:8000/recognize/' \
  -H 'accept: text/plain' \
  -H 'Content-Type: multipart/form-data' \
  -F 'image=@banknote.png;type=image/png'
```

## Installation

### Prerequisites
- Flutter SDK (^3.9.0)
- Dart SDK
- Android Studio / Xcode
- Running API server

### Setup

1. **Clone the repository**
   ```bash
   cd cashvision
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**
   - Update the `baseUrl` in `lib/services/api_service.dart` if needed
   - Ensure the API server is running and accessible

4. **Run the app**
   ```bash
   flutter run
   ```

## Permissions

### Android
The following permissions are required (already configured):
- Camera access
- Internet access
- Vibration

### iOS
Camera usage description is required in Info.plist

## User Flow

1. **App Launch** → Camera initializes automatically
2. **Capture Image** → User presses button → Image saved
3. **API Processing** → Image uploaded → Response awaited
4. **Result Display** → Shows denomination → Voice announcement → Returns to ready

## Configuration

### Changing API Endpoint

Edit `lib/services/api_service.dart`:

```dart
static const String baseUrl = 'http://YOUR_SERVER_IP:PORT';
```

## Troubleshooting

### Camera not initializing
- Check camera permissions in device settings

### API connection failed
- Ensure API server is running at configured endpoint
- Check network connectivity
- For Android emulator, use `10.0.2.2` instead of `localhost`

### No audio feedback
- Check device volume settings
- Ensure TTS is enabled in app settings

## Development

```bash
# Run tests
flutter test

# Code analysis
flutter analyze

# Build for production
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

---

**Note:** This app requires an active internet connection and a running API server to function.
