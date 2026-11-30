// import 'package:flutter/widgets.dart';
// import 'package:get/get.dart';
//
// import '../../../../app/routes/app_routes.dart';
// import '../../domain/entities/user.dart';
// import '../../domain/usecases/register_user.dart';
//
// class RegisterController extends GetxController {
//   final RegisterUser registerUser;
//
//   RegisterController({required this.registerUser});
//
//   // OTP Controller
//   final otpController = TextEditingController();
//
//   // Reactive Variables
//   final Rxn<User> user = Rxn<User>();
//
//   final isLoading = false.obs;
//   final isVerifyingOtp = false.obs;
//
//   final errorMessage = ''.obs;
//
//   // Roles
//   final List<String> roles = ['user', 'admin'];
//
//   final selectedUser = 'user'.obs;
//
//   // Pending Registration Data
//   String? pendingName;
//   String? pendingEmail;
//   String? pendingPassword;
//   String? pendingRole;
//   String? pendingAdminKey;
//
//   // START REGISTRATION
//   void startRegistration({
//     required String name,
//     required String email,
//     required String password,
//     required String role,
//     required String adminKey,
//   }) {
//     errorMessage.value = '';
//
//     if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
//       errorMessage.value = 'Please fill in all fields.';
//       return;
//     }
//
//     if (password.length < 6) {
//       errorMessage.value = 'Password must be at least 6 characters.';
//       return;
//     }
//
//     // Store temporary registration data
//     pendingName = name.trim();
//     pendingEmail = email.trim();
//     pendingPassword = password;
//     pendingRole = role.toLowerCase();
//     pendingAdminKey = adminKey;
//
//     otpController.clear();
//
//     // Navigate to OTP
//     Get.toNamed(AppRoutes.otp);
//   }
//
//   // VERIFY OTP
//   Future<bool> verifyOtp(String otp) async {
//     if (isVerifyingOtp.value) return false;
//
//     errorMessage.value = '';
//
//     if (otp.length != 6) {
//       errorMessage.value = 'Please enter a valid 6-digit OTP.';
//       return false;
//     }
//
//     // Demo OTP
//     if (otp != '764764') {
//       errorMessage.value = 'Invalid OTP. Please try again.';
//       return false;
//     }
//
//     // Check pending registration
//     if (pendingName == null ||
//         pendingEmail == null ||
//         pendingPassword == null ||
//         pendingRole == null) {
//       errorMessage.value = 'Registration session expired.';
//       return false;
//     }
//
//     try {
//       isVerifyingOtp.value = true;
//
//       final success = await register(
//         name: pendingName!,
//         email: pendingEmail!,
//         password: pendingPassword!,
//         role: pendingRole!,
//         adminKey: pendingAdminKey ?? '',
//       );
//
//       if (!success) return false;
//
//       clearPendingRegistration();
//
//       otpController.clear();
//
//       return true;
//     } finally {
//       isVerifyingOtp.value = false;
//     }
//   }
//
//   // REGISTER
//   Future<bool> register({
//     required String name,
//     required String email,
//     required String password,
//     required String role,
//     required String adminKey,
//   }) async {
//     try {
//       isLoading.value = true;
//       errorMessage.value = '';
//
//       final result = await registerUser(
//         name: name,
//         email: email,
//         password: password,
//         role: role,
//         adminKey: adminKey,
//       );
//
//       user.value = result;
//
//       return true;
//     } catch (e) {
//       errorMessage.value = e.toString();
//       return false;
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   // CLEAR PENDING DATA
//   void clearPendingRegistration() {
//     pendingName = null;
//     pendingEmail = null;
//     pendingPassword = null;
//     pendingRole = null;
//     pendingAdminKey = null;
//   }
//
//   @override
//   void onClose() {
//     otpController.dispose();
//     clearPendingRegistration();
//
//     super.onClose();
//   }
// }
