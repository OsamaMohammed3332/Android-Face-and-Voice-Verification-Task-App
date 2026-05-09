import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'camera_utils.dart';
import '../services/tts_service.dart';
import '../services/camera_manager_service.dart';

export 'verification_state.dart';
import 'verification_state.dart';

class VerificationViewModel extends AsyncNotifier<VerificationState> {
  late final FaceDetector _faceDetector;
  bool _isProcessingFrame = false;
  bool _isProcessingStep = false;

  @override
  Future<VerificationState> build() async {
    final ttsService = ref.read(ttsServiceProvider);
    await ttsService.initialize();

    final cameraService = ref.read(cameraManagerServiceProvider);

    // Make controller nullable so we can handle failure safely
    CameraController? controller;
    String? initializationError;

    try {
      // Try to initialize the camera
      controller = await cameraService.initialize();

      // Setup ML Kit Face Detector (Only runs if camera succeeds)
      final options = FaceDetectorOptions(
        enableClassification: true,
        enableTracking: true,
        enableContours: false,
        enableLandmarks: false,
      );
      _faceDetector = FaceDetector(options: options);

      await cameraService.startRecording(
        onAvailable: (CameraImage image) async {
          if (_isProcessingFrame) return;
          _isProcessingFrame = true;

          try {
            final inputImage = inputImageFromCameraImage(
              image,
              controller!.description,
            );
            if (inputImage != null) {
              final faces = await _faceDetector.processImage(inputImage);
              _processFaces(faces);
            }
          } catch (e) {
            debugPrint(e.toString());
          } finally {
            _isProcessingFrame = false;
          }
        },
      );

      // Schedule TTS
      Future.microtask(() => ttsService.speak("Blink your eyes to start"));
    } on PermissionPermanentlyDeniedException catch (_) {
      // Catch it and set a flag instead of crashing build()
      initializationError = 'permanently_denied';
    } on PermissionDeniedException catch (_) {
      initializationError = 'denied';
    } catch (e) {
      initializationError = e.toString();
    }

    // Return a SUCCESSFUL state, but pass the error string so the UI can react
    return VerificationState(
      cameraController: controller, // This will be null if it failed
      isInitializing: false,
      instructionText: initializationError != null
          ? "Permission Denied"
          : "Blink your eyes to start",
      isRecording: controller != null,
      errorText: initializationError,
    );
  }

  void _processFaces(List<Face> faces) {
    if (faces.isEmpty) {
      if (state.value?.errorText != "No face detected" &&
          state.value?.currentStep != VerificationStep.completed) {
        state = AsyncData(
          state.value!.copyWith(
            errorText: "No face detected",
            clearError: false,
          ),
        );
      }
      return;
    }

    if (_isProcessingStep ||
        state.value?.currentStep == VerificationStep.completed) {
      return;
    }

    final face = faces.first;

    // Clear previous error if face is detected
    if (state.value?.errorText == "No face detected") {
      state = AsyncData(state.value!.copyWith(clearError: true));
    }

    final leftEyeOpenProb = face.leftEyeOpenProbability;
    final rightEyeOpenProb = face.rightEyeOpenProbability;
    final headEulerAngleY = face.headEulerAngleY; // rotation left/right

    _evaluateStep(leftEyeOpenProb, rightEyeOpenProb, headEulerAngleY);
  }

  Future<void> _evaluateStep(
    double? leftEye,
    double? rightEye,
    double? headY,
  ) async {
    final currentState = state.value!;

    switch (currentState.currentStep) {
      case VerificationStep.blink:
        if (leftEye != null &&
            rightEye != null &&
            leftEye < 0.2 &&
            rightEye < 0.2) {
          await _advanceStep(VerificationStep.turnLeft, "Turn your left side");
        }
        break;

      case VerificationStep.turnLeft:
        if (headY != null) {
          if (headY > 25) {
            await _advanceStep(
              VerificationStep.turnRight,
              "Turn your right side",
              successDelay: const Duration(seconds: 5),
            );
          } else if (headY < -20) {
            _setError("Wrong Direction");
          } else {
            _clearError();
          }
        }
        break;

      case VerificationStep.turnRight:
        if (headY != null) {
          if (headY < -25) {
            // User turned right
            await _advanceStep(
              VerificationStep.lookStraight,
              "Look straight",
              successDelay: const Duration(seconds: 5),
            );
          } else if (headY > 25) {
            _setError("Wrong Direction");
          } else {
            _clearError();
          }
        }
        break;

      case VerificationStep.lookStraight:
        if (headY != null) {
          if (headY > -10 && headY < 10) {
            String randomNum = "12345";
            try {
              const platform = MethodChannel('com.example.app/random');
              final String? result = await platform.invokeMethod(
                'generateRandomNumbers',
              );
              if (result != null) {
                randomNum = result;
              }
            } catch (e) {
              randomNum = (10000 + Random().nextInt(90000))
                  .toString(); // Fallback
            }

            state = AsyncData(
              state.value!.copyWith(isSuccess: true, clearError: true),
            );
            _isProcessingStep = true;
            await Future.delayed(const Duration(seconds: 1));

            state = AsyncData(
              state.value!.copyWith(
                isSuccess: false,
                currentStep: VerificationStep.readNumbers,
                instructionText: "Read these numbers aloud",
                showRandomNumbers: true,
                randomNumbers: randomNum,
              ),
            );
            await ref
                .read(ttsServiceProvider)
                .speak("Read the numbers on the screen");

            // Continue recording while user reads the numbers aloud
            await Future.delayed(const Duration(seconds: 10));

            // Stop recording and save after speech timeout
            final cameraService = ref.read(cameraManagerServiceProvider);
            await cameraService.stopAndSaveRecording();

            await _completeVerification();
          }
        }
        break;

      case VerificationStep.readNumbers:
      case VerificationStep.completed:
        break;
    }
  }

  Future<void> _completeVerification() async {
    state = AsyncData(
      state.value!.copyWith(
        currentStep: VerificationStep.completed,
        clearError: true,
      ),
    );
    _isProcessingStep = false;
  }

  Future<void> _advanceStep(
    VerificationStep nextStep,
    String instruction, {
    Duration successDelay = const Duration(milliseconds: 1000),
  }) async {
    _isProcessingStep = true;

    // Show success state
    state = AsyncData(state.value!.copyWith(isSuccess: true, clearError: true));

    await Future.delayed(successDelay);

    state = AsyncData(
      state.value!.copyWith(
        isSuccess: false,
        currentStep: nextStep,
        instructionText: instruction,
      ),
    );

    await ref.read(ttsServiceProvider).speak(instruction);

    // Give user time to process before evaluating next step
    await Future.delayed(const Duration(milliseconds: 1500));
    _isProcessingStep = false;
  }

  void _setError(String message) {
    if (state.value?.errorText != message) {
      state = AsyncData(state.value!.copyWith(errorText: message));
    }
  }

  void _clearError() {
    if (state.value?.errorText != null &&
        state.value?.errorText != "No face detected") {
      state = AsyncData(state.value!.copyWith(clearError: true));
    }
  }

  // Ensure all resources are disposed when leaving the screen
  void disposeCamera() {
    _faceDetector.close();
    ref.read(cameraManagerServiceProvider).dispose();
    ref.read(ttsServiceProvider).dispose();
  }
}

final verificationViewModelProvider =
    AsyncNotifierProvider.autoDispose<VerificationViewModel, VerificationState>(
      () => VerificationViewModel(),
    );
