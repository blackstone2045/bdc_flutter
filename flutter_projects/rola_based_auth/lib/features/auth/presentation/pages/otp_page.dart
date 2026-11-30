import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

import '../../../../app/routes/app_routes.dart';
import '../controllers/auth_controller.dart';

class OtpPage extends GetView<AuthController> {
  const OtpPage({super.key});

  Future<void> verifyOtp() async {
    if (controller.isVerifyingOtp.value) return;

    final otp = controller.otpController.text.trim();

    if (otp.length != 6) {
      controller.errorMessage.value = 'Please enter 6 digit OTP.';
      return;
    }

    final success = await controller.verifyOtp(otp);

    if (success) {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 55,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('OTP Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.vertical -
                kToolbarHeight -
                40,
          ),
          child: IntrinsicHeight(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.mark_email_read_outlined,
                  size: 75,
                  color: Colors.blue,
                ),

                const SizedBox(height: 20),

                const Text(
                  'OTP Verification',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Enter the 6-digit OTP to verify your account.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 35),

                Pinput(
                  length: 6,
                  controller: controller.otpController,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofocus: true,
                  onChanged: (_) {
                    controller.errorMessage.value = '';
                  },
                  onCompleted: (_) {
                    verifyOtp();
                  },
                ),

                const SizedBox(height: 25),

                Obx(() {
                  if (controller.isVerifyingOtp.value) {
                    return const CircularProgressIndicator();
                  }

                  return const SizedBox.shrink();
                }),

                const SizedBox(height: 15),

                Obx(() {
                  if (controller.errorMessage.value.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  );
                }),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: controller.isVerifyingOtp.value
                          ? null
                          : verifyOtp,
                      child: const Text('Verify OTP'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
