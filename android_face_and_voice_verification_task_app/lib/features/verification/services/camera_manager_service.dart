import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';

/// Thrown when the user denies camera/microphone permissions after retry.
class PermissionDeniedException implements Exception {
  final String message;
  const PermissionDeniedException(this.message);

  @override
  String toString() => message;
}

/// Thrown when the user selects "Don't ask again" or permanently denies permissions.
class PermissionPermanentlyDeniedException implements Exception {
  final String message;
  const PermissionPermanentlyDeniedException(this.message);

  @override
  String toString() => message;
}

final cameraManagerServiceProvider = Provider<CameraManagerService>((ref) {
  final service = CameraManagerService();
  ref.onDispose(() => service.dispose());
  return service;
});

class CameraManagerService {
  CameraController? _cameraController;

  CameraController? get controller => _cameraController;

  Future<CameraController> initialize() async {
    // First attempt
    var statuses = await [
      Permission.camera,
      Permission.microphone,
      Permission.speech,
    ].request();

    final cameraStatus = statuses[Permission.camera];
    final micStatus = statuses[Permission.microphone];

    // 1. Check for permanently denied first
    if (cameraStatus == PermissionStatus.permanentlyDenied ||
        micStatus == PermissionStatus.permanentlyDenied) {
      throw const PermissionPermanentlyDeniedException(
        'Permissions permanently denied.',
      );
    }

    // 2. Check for standard denial
    if (cameraStatus == PermissionStatus.denied ||
        micStatus == PermissionStatus.denied) {
      throw const PermissionDeniedException(
        'Camera and microphone permissions are required.',
      );
    }

    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: true, // Re-enable audio for the final recording
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    await _cameraController!.initialize();
    return _cameraController!;
  }

  Future<void> startRecording({
    void Function(CameraImage image)? onAvailable,
  }) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (_cameraController!.value.isRecordingVideo) return;
    await _cameraController!.startVideoRecording(onAvailable: onAvailable);
  }

  Future<String?> stopAndSaveRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return null;
    }
    if (!_cameraController!.value.isRecordingVideo) return null;

    final file = await _cameraController!.stopVideoRecording();
    try {
      final directory = await getApplicationDocumentsDirectory();
      final newPath =
          '${directory.path}/verification_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      await file.saveTo(newPath);

      // Save to gallery so the user can find it
      await GallerySaver.saveVideo(newPath, albumName: 'Verification');

      return newPath;
    } catch (e) {
      return file.path;
    }
  }

  void dispose() {
    _cameraController?.dispose();
  }
}
