import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

import '../../../../app/routes/app_routes.dart';
import '../controllers/auth_controller.dart';

class OtpPage extends GetView<AuthController> {
  const OtpPage({super.key});

  Future<void> verifyOtp() async {
    final success = await controller.verifyOtp(
      controller.otpController.text.trim(),
    );

    if (success) {
      final role = controller.user.value?.role;

      if (role == 'admin') {
        Get.offAllNamed(AppRoutes.adminDashboard);
      } else {
        Get.offAllNamed(AppRoutes.userDashboard);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 55,
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('OTP Verification')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 60),

              const Icon(
                Icons.mark_email_read_outlined,
                size: 75,
                color: Colors.blue,
              ),

              const SizedBox(height: 25),

              const Text(
                'OTP Verification',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              const Text(
                'Enter your 6-digit verification code.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 35),

              Pinput(
                length: 6,
                controller: controller.otpController,
                defaultPinTheme: defaultPinTheme,
                keyboardType: TextInputType.number,
                onCompleted: (_) => verifyOtp(),
              ),

              const SizedBox(height: 25),

              Obx(() {
                if (controller.errorMessage.value.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: Colors.red),
                );
              }),

              const SizedBox(height: 20),

              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isVerifyingOtp.value
                        ? null
                        : verifyOtp,
                    child: controller.isVerifyingOtp.value
                        ? const CircularProgressIndicator()
                        : const Text('Verify OTP'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
