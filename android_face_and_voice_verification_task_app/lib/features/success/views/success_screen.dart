import 'package:android_face_and_voice_verification_task_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../common/widgets/primary_button.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(AppConstants.padding),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                  size: 100,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Verification Completed\nSuccessfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black87Color,
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  'Your face and voice verification have been successfully recorded and saved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppColors.black54Color),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(AppConstants.padding),
                child: PrimaryButton(
                  text: 'Finish',
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.splashScreen,
                      (route) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
