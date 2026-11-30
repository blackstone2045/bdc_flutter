import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final controller = Get.find<AuthController>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void submitRegistration() {
    controller.startRegistration(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
      role: controller.selectedUser.value.toLowerCase(),
      adminKey: controller.selectedUser.value.toLowerCase() == 'admin'
          ? 'admin'
          : '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              Obx(
                () => DropdownButton<String>(
                  isExpanded: true,
                  value: controller.selectedUser.value,
                  items: controller.roles.map((String role) {
                    return DropdownMenuItem<String>(
                      value: role,
                      child: Text(role),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      controller.selectedUser.value = newValue;
                    }
                  },
                ),
              ),

              const SizedBox(height: 20),

              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : submitRegistration,
                    child: const Text('Continue to OTP'),
                  ),
                ),
              ),

              Obx(() {
                if (controller.errorMessage.value.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    controller.errorMessage.value,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../../../../app/routes/app_routes.dart';
// import '../controllers/auth_controller.dart';
//
// class RegisterPage extends StatelessWidget {
//   const RegisterPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<AuthController>();
//
//     final nameController = TextEditingController();
//     final emailController = TextEditingController();
//     final passwordController = TextEditingController();
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Register')),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             TextField(
//               controller: nameController,
//               decoration: const InputDecoration(
//                 labelText: 'Name',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 12),
//
//             TextField(
//               controller: emailController,
//               keyboardType: TextInputType.emailAddress,
//               decoration: const InputDecoration(
//                 labelText: 'Email',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 12),
//
//             TextField(
//               controller: passwordController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: 'Password',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//             Obx(
//               () => DropdownButton<String>(
//                 value: controller.selectedUser.value,
//                 items: controller.roles.map((String role) {
//                   return DropdownMenuItem<String>(
//                     value: role,
//                     child: Text(role),
//                   );
//                 }).toList(),
//                 onChanged: (String? newValue) {
//                   if (newValue != null) {
//                     controller.selectedUser.value = newValue;
//                     print(controller.selectedUser.value);
//                   }
//                 },
//               ),
//             ),
//             const SizedBox(height: 12),
//             Obx(() {
//               return ElevatedButton(
//                 onPressed: controller.isLoading.value
//                     ? null
//                     : () async {
//                         final success = await controller.register(
//                           name: nameController.text.trim(),
//                           email: emailController.text.trim(),
//                           password: passwordController.text,
//                           role: controller.selectedUser.value.toLowerCase(),
//                           adminKey: controller.selectedUser.value == 'admin'
//                               ? 'admin'
//                               : '',
//                         );
//
//                         if (success && controller.user.value!.role == 'admin') {
//                           Get.offAllNamed(AppRoutes.adminDashboard);
//                         } else {
//                           Get.offAllNamed(AppRoutes.userDashboard);
//                         }
//                         print(controller.errorMessage.value);
//                       },
//                 child: controller.isLoading.value
//                     ? const CircularProgressIndicator()
//                     : const Text('Register'),
//               );
//             }),
//
//             Obx(() {
//               if (controller.errorMessage.value.isEmpty) {
//                 return const SizedBox.shrink();
//               }
//
//               return Text(
//                 controller.errorMessage.value,
//                 style: const TextStyle(color: Colors.red),
//               );
//             }),
//           ],
//         ),
//       ),
//     );
//   }
// }
