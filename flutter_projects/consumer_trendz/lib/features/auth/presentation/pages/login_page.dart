import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends GetView<AuthController> {
  const LoginPage({super.key});

  Future<void> handleLogin() async {
    final success = await controller.login(
      email: controller.emailController.text.trim().toString(),
      password: controller.passwordController.text.trim().toString(),
    );

    if (!success) return;

    TextInput.finishAutofillContext(shouldSave: true);

    final role = controller.user.value?.role;

    if (role == 'admin') {
      Get.offAllNamed(AppRoutes.adminDashboard);
    } else if (role == 'user') {
      Get.offAllNamed(AppRoutes.userDashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: AutofillGroup(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: controller.passwordController,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),

              // const SizedBox(height: 20),
              //
              // Obx(
              //       () => CheckboxListTile(
              //     contentPadding: EdgeInsets.zero,
              //     title: const Text('Remember Me'),
              //     value: controller.rememberMe.value,
              //     onChanged: (value) {
              //       controller.rememberMe.value = value ?? false;
              //     },
              //   ),
              // ),
              const SizedBox(height: 16),

              Obx(() {
                return ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          await controller.login(
                            email: controller.emailController.text.trim().toString(),
                            password: controller.passwordController.text.trim().toString(),
                          );
                        },
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator()
                      : const Text('Login'),
                );
              }),

              const SizedBox(height: 12),

              Obx(() {
                if (controller.errorMessage.value.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: Colors.red),
                );
              }),

              TextButton(
                onPressed: () {
                  Get.toNamed(AppRoutes.register);
                },
                child: const Text('Create an account'),
              ),
              TextButton(
                onPressed: () {
                  Get.toNamed(AppRoutes.forgotPassword);
                },
                child: const Text('Forgot Password?'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
