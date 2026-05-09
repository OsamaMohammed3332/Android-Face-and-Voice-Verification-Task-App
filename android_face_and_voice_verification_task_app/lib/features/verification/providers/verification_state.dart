import 'package:camera/camera.dart';

enum VerificationStep {
  blink,
  turnLeft,
  turnRight,
  lookStraight,
  readNumbers,
  completed,
}

// The state class for the VerificationScreen
class VerificationState {
  final CameraController? cameraController;
  final bool isInitializing;
  final bool isRecording;
  final String instructionText;
  final bool showRandomNumbers;
  final String? randomNumbers;
  final String? errorText;
  final VerificationStep currentStep;
  final bool isSuccess;

  VerificationState({
    this.cameraController,
    this.isInitializing = true,
    this.isRecording = false,
    this.instructionText = "Please position your face within the frame",
    this.showRandomNumbers = false,
    this.randomNumbers,
    this.errorText,
    this.currentStep = VerificationStep.blink,
    this.isSuccess = false,
  });

  VerificationState copyWith({
    CameraController? cameraController,
    bool? isInitializing,
    bool? isRecording,
    String? instructionText,
    bool? showRandomNumbers,
    String? randomNumbers,
    String? errorText,
    VerificationStep? currentStep,
    bool? isSuccess,
    bool clearError = false,
  }) {
    return VerificationState(
      cameraController: cameraController ?? this.cameraController,
      isInitializing: isInitializing ?? this.isInitializing,
      isRecording: isRecording ?? this.isRecording,
      instructionText: instructionText ?? this.instructionText,
      showRandomNumbers: showRandomNumbers ?? this.showRandomNumbers,
      randomNumbers: randomNumbers ?? this.randomNumbers,
      errorText: clearError ? null : (errorText ?? this.errorText),
      currentStep: currentStep ?? this.currentStep,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}
