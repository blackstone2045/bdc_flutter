import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/register_user.dart';

class AuthController extends GetxController {
  final RegisterUser registerUser;
  final LoginUser loginUser;
  final GetCurrentUser getCurrentUser;
  final LogoutUser logoutUser;
  final TokenStorage tokenStorage;

  AuthController({
    required this.registerUser,
    required this.loginUser,
    required this.getCurrentUser,
    required this.logoutUser,
    required this.tokenStorage,
  });

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  final Rxn<User> user = Rxn<User>();

  final isLoading = false.obs;
  final isAuthenticated = false.obs;
  final errorMessage = ''.obs;
  final rememberMe = false.obs;
  final savedEmail = ''.obs;
  final List<String> roles = ['user', 'admin'];
  late final RxString selectedUser = roles.first.obs;
  @override
  void onInit() {
    super.onInit();

    loadSavedCredentials();
    checkRememberMeInit();
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String adminKey,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await registerUser(
        name: name,
        email: email,
        password: password,
        role: role,
        adminKey: adminKey,
      );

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

  // Login
  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await loginUser(email: email, password: password);

      user.value = result;
      isAuthenticated.value = true;
      // Remember Email
      if (rememberMe.value) {
        await tokenStorage.saveEmail(email.trim());
        await tokenStorage.savePassword(password.trim());
      } else {
        await tokenStorage.clearEmail();
        await tokenStorage.clearPassword();
      }

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Get current user
  Future<void> fetchCurrentUser() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await getCurrentUser();

      user.value = result;
      isAuthenticated.value = true;
    } catch (e) {
      user.value = null;
      isAuthenticated.value = false;

      // An invalid or expired token cannot be used.
      await tokenStorage.clearToken();
    } finally {
      isLoading.value = false;
    }
  }

  // Check authentication on app startup
  Future<void> checkRememberMeInit() async {
    if (tokenStorage.hasEmail && tokenStorage.hasPassword) {
      emailController.text = tokenStorage.getEmail() ?? '';
      passwordController.text = tokenStorage.getPassword() ?? '';
    }
    if (tokenStorage.hasToken) {
      await fetchCurrentUser();
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      isLoading.value = true;

      await logoutUser();

      user.value = null;
      isAuthenticated.value = false;

      Get.offAllNamed('/login');
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void loadSavedCredentials() {
    savedEmail.value = tokenStorage.getEmail() ?? '';
    passwordController.text = tokenStorage.getPassword() ?? '';

    rememberMe.value = savedEmail.value.isNotEmpty;
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    emailFocus.dispose();
    passwordFocus.dispose();

    super.onClose();
  }
}
