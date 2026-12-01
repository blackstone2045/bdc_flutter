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
        Get.offAllNamed(AppRoutes.adminDashboard);
        break;

      case 'user':
        Get.offAllNamed(AppRoutes.userDashboard);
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
        adminKey: selectedRole.value == 'admin' ? 'admin' : '',
      );

      user.value = result;
      isAuthenticated.value = true;

      navigateBasedOnRole();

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

  Future<void> changePass({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      successMessage.value = 'Password changed successfully';
    } on DioException catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
