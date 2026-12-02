import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/change_password.dart';
import '../../domain/usecases/forgot_password.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/refresh_tokens.dart';
import '../../domain/usecases/register_user.dart';
import '../../domain/usecases/update_profile.dart';

class AuthController extends GetxController {
  final RegisterUser registerUser;
  final LoginUser loginUser;
  final GetCurrentUser getCurrentUser;
  final LogoutUser logoutUser;
  final TokenStorage tokenStorage;
  final UpdateProfile updateProfile;
  final RefreshTokens refreshTokens;
  final ForgotPassword forgotPassword;
  final ChangePassword changePassword;
  AuthController({
    required this.registerUser,
    required this.loginUser,
    required this.getCurrentUser,
    required this.logoutUser,
    required this.tokenStorage,
    required this.updateProfile,
    required this.refreshTokens,
    required this.forgotPassword,
    required this.changePassword,
  });

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final newPasswordController = TextEditingController();

  final Rxn<User> user = Rxn<User>();

  RxBool isAuthenticated = false.obs;
  RxBool isLoading = false.obs;

  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;
  final List<String> roles = ['user', 'admin'];
  late final RxString selectedRole = roles.first.obs;

  void navigateBasedOnRole() {
    final role = user.value?.role.toLowerCase().trim();

    switch (role) {
      case 'admin':
        Get.offAllNamed(AppRoutes.productsPage);
        break;

      case 'user':
        Get.offAllNamed(AppRoutes.productsPage);
        break;

      default:
        isAuthenticated.value = false;
        user.value = null;

        Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? role,
    String? adminKey,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await registerUser(
        name: name,
        email: email,
        password: password,
        role: selectedRole.value,
        adminKey: selectedRole.value == 'admin'
            ? '51f9fce486e514ec47043f22db7fc0352a4957e7865f3d1e'
            : '',
      );

      user.value = result;
      isAuthenticated.value = true;

      navigateBasedOnRole();
      nameController.clear();
      emailController.clear();
      passwordController.clear();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await loginUser(email: email, password: password);

      user.value = result;
      isAuthenticated.value = true;

      navigateBasedOnRole();
      emailController.clear();
      passwordController.clear();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Current user
  Future<bool> fetchCurrentUser() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await getCurrentUser();

      user.value = result;
      isAuthenticated.value = true;

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> checkAuthentication() async {
    if (!await tokenStorage.hasTokens) {
      user.value = null;
      isAuthenticated.value = false;
      return false;
    }

    final success = await fetchCurrentUser();

    if (success) {
      navigateBasedOnRole();
      return true;
    }

    return false;
  }

  Future<bool> sendPasswordResetLink({required String email}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await forgotPassword(email: email);

      successMessage.value =
          'If the account exists, a reset link has been sent.';

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await logoutUser();

      user.value = null;
      isAuthenticated.value = false;

      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> changePass({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      successMessage.value = '';

      await changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      successMessage.value = 'Password changed successfully';

      passwordController.clear();
      newPasswordController.clear();

      // Loading বন্ধ
      isLoading.value = false;

      // Change Password page থেকে Dashboard-এ ফিরে যাও
      if (Get.currentRoute == AppRoutes.changePassword) {
        Get.back();
      }

      Get.snackbar(
        'Success',
        successMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on DioException catch (e) {
      final responseData = e.response?.data;

      errorMessage.value = responseData is Map
          ? responseData['message']?.toString() ?? 'Something went wrong'
          : 'Something went wrong';

      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } catch (e) {
      errorMessage.value = e.toString();

      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateUserProfile({required String name}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      successMessage.value = '';

      final updatedUser = await updateProfile(name: name.trim());

      user.value = updatedUser;

      successMessage.value = 'Profile updated successfully';

      nameController.clear();

      // প্রথমে loading বন্ধ করো
      isLoading.value = false;

      // Dialog বন্ধ করো
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      Get.snackbar(
        'Success',
        successMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on DioException catch (e) {
      final responseData = e.response?.data;

      errorMessage.value = responseData is Map
          ? responseData['message']?.toString() ?? 'Something went wrong'
          : 'Something went wrong';

      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } catch (e) {
      errorMessage.value = e.toString();

      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    newPasswordController.dispose();

    super.onClose();
  }
}
