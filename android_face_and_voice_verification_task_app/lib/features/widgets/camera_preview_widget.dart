import 'package:android_face_and_voice_verification_task_app/core/theme/app_theme.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewBox extends StatelessWidget {
  final bool isSuccess;
  final String? errorText;
  final CameraController? cameraController;

  const CameraPreviewBox({
    super.key,
    required this.isSuccess,
    this.errorText,
    this.cameraController,
  });

  @override
  Widget build(BuildContext context) {
    Color currentBorderColor = AppColors.grayColor;
    if (isSuccess) {
      currentBorderColor = AppColors.success;
    } else if (errorText != null) {
      currentBorderColor = AppColors.error;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: MediaQuery.sizeOf(context).width * 0.85,
      height: MediaQuery.sizeOf(context).height * 0.55,
      decoration: BoxDecoration(
        border: Border.all(color: currentBorderColor, width: 8.0),
        borderRadius: BorderRadius.circular(20),
        boxShadow: isSuccess
            ? [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
            : (errorText != null
                  ? [
                      BoxShadow(
                        color: AppColors.error.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ]
                  : []),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: cameraController != null && cameraController!.value.isInitialized
            ? Builder(
                builder: (context) {
                  final previewSize = cameraController!.value.previewSize;
                  final width = previewSize?.height ?? 1080;
                  final height = previewSize?.width ?? 1920;
                  return FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: CameraPreview(cameraController!),
                      ),
                    ),
                  );
                },
              )
            : Container(
                color: AppColors.surface,
                child: const Center(
                  child: Icon(
                    Icons.camera_alt,
                    color: Colors.white54,
                    size: 64,
                  ),
                ),
              ),
      ),
    );
  }
}
