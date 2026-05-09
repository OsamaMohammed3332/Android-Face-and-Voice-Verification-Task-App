import 'package:android_face_and_voice_verification_task_app/features/widgets/camera_preview_widget.dart';
import 'package:android_face_and_voice_verification_task_app/features/widgets/random_numbers_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/verification_view_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(verificationViewModelProvider);

    ref.listen(verificationViewModelProvider, (previous, next) {
      if (next is AsyncData) {
        final state = next.value;
        if (state == null) return;

        // 1. Handle Success
        if (state.currentStep == VerificationStep.completed) {
          ref.read(verificationViewModelProvider.notifier).disposeCamera();
          Navigator.of(context).pushReplacementNamed(AppRoutes.successScreen);
        }

        // 2. Handle Permanently Denied
        if (state.errorText == 'permanently_denied' &&
            previous?.value?.errorText != 'permanently_denied') {
          _showPermanentlyDeniedDialog(context);
        }
        // 3. Handle Normal Deny
        else if (state.errorText == 'denied' &&
            previous?.value?.errorText != 'denied') {
          _handleNormalDeny(context);
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: stateAsync.when(
          loading: () => const _LoadingIndicator(),
          error: (error, stack) => Center(
            child: Text(
              'Error: $error',
              style: const TextStyle(color: AppColors.error),
              textAlign: TextAlign.center,
            ),
          ),
          data: (state) {
            return Column(
              children: [
                const SizedBox(height: 24),

                // 1. Instruction Text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    state.instructionText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // 2. Camera Preview
                Expanded(
                  child: Center(
                    child: CameraPreviewBox(
                      isSuccess: state.isSuccess,
                      errorText: state.errorText,
                      cameraController: state.cameraController,
                    ),
                  ),
                ),

                // 3. Error Text
                if (state.errorText != null &&
                    state.errorText != 'denied' &&
                    state.errorText != 'permanently_denied')
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Text(
                      state.errorText!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                // 4. Random Numbers
                RandomNumbersDisplay(
                  showNumbers: state.showRandomNumbers,
                  numbers: state.randomNumbers,
                ),

                const SizedBox(height: 40),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- Extracted Navigation/Dialog Logic ---

  void _showPermanentlyDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Permissions Required',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: const Text(
            'Camera and Microphone permissions have been permanently denied. Please open your device settings to grant them manually.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.splashScreen,
                  (route) => false,
                );
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.grayColor),
              ),
            ),
            TextButton(
              onPressed: () {
                openAppSettings();
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.splashScreen,
                  (route) => false,
                );
              },
              child: const Text(
                'Open Settings',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  void _handleNormalDeny(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Camera & Microphone permissions are required to proceed.',
        ),
        backgroundColor: AppColors.error,
        duration: Duration(seconds: 4),
      ),
    );

    navigator.pushNamedAndRemoveUntil(AppRoutes.splashScreen, (route) => false);
  }
}

// --- Extracted UI Widget ---

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16),
          Text(
            'Initializing Camera...',
            style: TextStyle(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
