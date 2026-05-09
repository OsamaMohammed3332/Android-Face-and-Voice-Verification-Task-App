# 🔐 Android Face & Voice Verification Task App

A Flutter-based Android application that performs a guided **face verification and liveness detection** flow using the device camera, microphone, voice instructions, and face/eye/head movement detection.

The app guides the user through multiple verification actions including blinking, head movement, and reading random numbers aloud — all while continuously recording video and audio.

---

## 📋 Table of Contents

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Architecture](#-architecture)
- [Project Structure](#-project-structure)
- [Setup Instructions](#-setup-instructions)
- [How It Works](#-how-it-works)
- [Permissions](#-permissions)

---

## ✨ Features

- ✅ **Eye Blink Detection** — Detects both eyes closed simultaneously using ML Kit classification
- ✅ **Head Movement Verification** — Detects left turn, right turn, and look-straight via `headEulerAngleY`
- ✅ **Voice Instructions (TTS)** — Speaks each instruction aloud using Android TextToSpeech
- ✅ **Random Number Generation** — Generates 5-digit numbers via **native Kotlin** `MethodChannel`
- ✅ **Continuous Video/Audio Recording** — Records the entire verification process using CameraX
- ✅ **Visual Feedback** — Color-coded borders (green = success, red = error, gray = neutral)
- ✅ **Gallery Save** — Saves the verification video to the device gallery
- ✅ **Permission Handling** — Retry logic with graceful fallback to splash screen
- ✅ **Front Camera** — Uses the front-facing camera for face verification

---

## 🛠 Tech Stack

| Category               | Technology                          |
|------------------------|-------------------------------------|
| **Framework**          | Flutter (Dart)                      |
| **State Management**   | Riverpod (`AsyncNotifier`)          |
| **Camera**             | Flutter `camera` plugin (CameraX)   |
| **Face Detection**     | Google ML Kit Face Detection        |
| **Text-to-Speech**     | Flutter TTS (`flutter_tts`)         |
| **Random Numbers**     | Native Kotlin via `MethodChannel`   |
| **Permissions**        | `permission_handler`                |
| **Video Storage**      | `path_provider` + `gallery_saver_plus` |
| **Architecture**       | MVVM-by-Feature                     |

---

## 🏗 Architecture

The app follows the **MVVM-by-Feature** (Model-View-ViewModel) architecture pattern, with service-layer abstractions for hardware interactions.

### Architecture Diagram

```
┌─────────────────────────────────────────────────────┐
│                    UI Layer                         │
│                                                     │
│  ┌─────────────┐ ┌──────────────┐ ┌──────────────┐ │
│  │   Splash    │ │ Verification │ │   Success    │ │
│  │   Screen    │ │   Screen     │ │   Screen     │ │
│  └─────────────┘ └──────┬───────┘ └──────────────┘ │
│                         │ watches                   │
├─────────────────────────┼───────────────────────────┤
│                  State Layer                        │
│                         │                           │
│              ┌──────────▼──────────┐                │
│              │VerificationViewModel │                │
│              │  (AsyncNotifier)    │                │
│              └──┬──────┬───────┬──┘                 │
│                 │      │       │                     │
├─────────────────┼──────┼───────┼─────────────────────┤
│              Service Layer                          │
│                 │      │       │                     │
│    ┌────────────▼┐ ┌───▼────┐ ┌▼──────────────────┐ │
│    │CameraManager│ │  TTS   │ │  ML Kit Face      │ │
│    │  Service    │ │Service │ │  Detector         │ │
│    └─────────────┘ └────────┘ └───────────────────┘ │
│                                                     │
├─────────────────────────────────────────────────────┤
│              Native Layer (Kotlin)                  │
│                                                     │
│    ┌─────────────────────────────────┐              │
│    │ MethodChannel: Random Numbers   │              │
│    └─────────────────────────────────┘              │
└─────────────────────────────────────────────────────┘
```

### Key Architectural Decisions

1. **ViewModel as Orchestrator** — `VerificationViewModel` manages the state machine (`blink → turnLeft → turnRight → lookStraight → readNumbers → completed`) and delegates hardware operations to dedicated services.

2. **Service Layer** — Hardware-related concerns are extracted into providers:
   - `CameraManagerService` — Camera lifecycle, permissions, recording, and gallery save
   - `TtsService` — Text-to-speech initialization and speaking
   - `SttService` — Speech-to-text (reserved; Android hardware prevents concurrent mic usage with CameraX recording)

3. **State Separation** — `VerificationState` and `VerificationStep` enum live in their own file (`verification_state.dart`), re-exported via the ViewModel for backward compatibility (barrel pattern).

4. **Native Integration** — Random number generation uses a Kotlin `MethodChannel` in `MainActivity.kt`, fulfilling the "Native Kotlin logic" requirement with a Dart fallback.

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point (ProviderScope)
├── app.dart                           # MaterialApp with routes
├── core/
│   ├── routes/
│   │   └── app_routes.dart            # Named route definitions
│   └── theme/
│       └── app_theme.dart             # Colors, constants, design tokens
├── common/
│   └── widgets/
│       └── primary_button.dart        # Reusable button widget
└── features/
    ├── splash/
    │   └── views/
    │       └── splash_screen.dart      # Welcome screen with "Continue" button
    ├── success/
    │   └── views/
    │       └── success_screen.dart     # Completion screen with "Finish" button
    └── verification/
        ├── providers/
        │   ├── verification_view_model.dart  # State machine + orchestrator
        │   ├── verification_state.dart       # State class + VerificationStep enum
        │   └── camera_utils.dart             # CameraImage → InputImage converter
        ├── services/
        │   ├── camera_manager_service.dart   # Camera, permissions, recording
        │   ├── tts_service.dart              # Text-to-speech wrapper
        │   └── stt_service.dart              # Speech-to-text wrapper (reserved)
        └── views/
            └── verification_screen.dart      # Verification screen
            └── widgets/
                ├── camera_preview_widget.dart  # Camera preview widget
                └── random_numbers_widget.dart  # Random numbers display widget

android/
└── app/src/main/kotlin/.../
    └── MainActivity.kt               # Native Kotlin MethodChannel for random numbers
```

---

## 🚀 Setup Instructions

### Prerequisites

- **Flutter SDK** ≥ 3.9.2
- **Dart SDK** ≥ 3.9.2
- **Android Studio** with Android SDK
- **Physical Android device** (camera + ML Kit don't work on emulators)
- **Java 17** (required for Android Gradle Plugin 8.x)

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/OsamaMohammed3332/Android-Face-and-Voice-Verification-Task-App.git
   cd Android-Face-and-Voice-Verification-Task-App/android_face_and_voice_verification_task_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Connect a physical Android device**
   - Enable Developer Options and USB Debugging on your device
   - Verify connection:
     ```bash
     flutter devices
     ```

4. **Run the app**
   ```bash
   flutter run
   ```

5. **Grant permissions** when prompted:
   - Camera
   - Microphone
   - Speech Recognition

### Build APK (optional)

```bash
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

---

## ⚙️ How It Works

### Verification Flow (State Machine)

```
[BLINK] ──▶ [TURN LEFT] ──▶ [TURN RIGHT] ──▶ [LOOK STRAIGHT] ──▶ [READ NUMBERS] ──▶ [COMPLETED]
```

| Step | Detection Method | Threshold | Visual Feedback |
|------|-----------------|-----------|-----------------|
| **Blink** | `leftEyeOpenProbability` + `rightEyeOpenProbability` | Both < 0.2 | Green border on success |
| **Turn Left** | `headEulerAngleY` | > 25° | Green border + 5s recording hold |
| **Turn Right** | `headEulerAngleY` | < -25° | Green border + 5s recording hold |
| **Look Straight** | `headEulerAngleY` | Between -10° and 10° | Green border |
| **Read Numbers** | Audio captured in video | 10s timeout | Numbers displayed on screen |

### Camera + Face Detection Pipeline

On Android CameraX, `startImageStream()` and `startVideoRecording()` are **mutually exclusive**. The solution:

```dart
// Start recording WITH face detection callback
await controller.startVideoRecording(
  onAvailable: (CameraImage image) {
    // Process each frame with ML Kit
    final inputImage = inputImageFromCameraImage(image, camera);
    final faces = faceDetector.processImage(inputImage);
    processFaces(faces);
  },
);
```

This uses the `onAvailable` callback of `startVideoRecording()` to receive image frames **during** recording — the only way to do both simultaneously on Android.

### Native Kotlin Integration

Random number generation uses a `MethodChannel` to execute native Kotlin code:

```kotlin
// MainActivity.kt
MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
  .setMethodCallHandler { call, result ->
    if (call.method == "generateRandomNumbers") {
      val randomNum = Random.nextInt(10000, 99999).toString()
      result.success(randomNum)
    }
  }
```

With a Dart fallback if the native call fails:
```dart
randomNum = (10000 + Random().nextInt(90000)).toString();
```

---

## 📱 Permissions

The app requires the following permissions (configured in `AndroidManifest.xml`):

| Permission | Purpose |
|-----------|---------|
| `CAMERA` | Front camera for face detection and video recording |
| `RECORD_AUDIO` | Audio recording during verification |
| `INTERNET` | ML Kit model downloads |
| `SPEECH` | Speech recognition (reserved for future use) |

---

## 📦 Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^3.3.1 | State management (AsyncNotifier) |
| `camera` | ^0.12.0+1 | Camera access and video recording |
| `google_mlkit_face_detection` | ^0.13.2 | Face, blink, and head movement detection |
| `flutter_tts` | ^4.2.5 | Text-to-speech voice instructions |
| `permission_handler` | ^12.0.1 | Runtime permission management |
| `path_provider` | ^2.1.5 | Local file storage paths |
| `speech_to_text` | ^7.3.0 | Speech recognition (reserved; mic locked by CameraX during recording) |
| `gallery_saver_plus` | ^3.2.9 | Save video to device gallery |

---

## 📄 License

This project is developed as a **technical assessment task**.