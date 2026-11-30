import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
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

  // TEXT CONTROLLERS

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  // OTP Controller
  final otpController = TextEditingController();

  // REACTIVE VARIABLES

  final Rxn<User> user = Rxn<User>();

  final isLoading = false.obs;
  final isAuthenticated = false.obs;
  final errorMessage = ''.obs;

  // Remember Me
  final rememberMe = false.obs;
  final savedEmail = ''.obs;

  // Roles
  final List<String> roles = ['user', 'admin'];
  late final RxString selectedUser = roles.first.obs;

  // OTP Loading
  final isVerifyingOtp = false.obs;

  // TEMPORARY REGISTRATION DATA

  String? pendingName;
  String? pendingEmail;
  String? pendingPassword;
  String? pendingRole;
  String? pendingAdminKey;

  // INITIALIZATION

  @override
  void onInit() {
    super.onInit();

    loadSavedCredentials();
    checkRememberMeInit();
  }

  // START REGISTRATION

  void startRegistration({
    required String name,
    required String email,
    required String password,
    required String role,
    required String adminKey,
  }) {
    errorMessage.value = '';

    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      errorMessage.value = 'Please fill in all fields.';
      return;
    }

    // Store registration data temporarily
    pendingName = name.trim();
    pendingEmail = email.trim();
    pendingPassword = password;
    pendingRole = role.toLowerCase();
    pendingAdminKey = adminKey;

    otpController.clear();

    // Navigate to OTP page
    Get.toNamed(AppRoutes.otp);
  }

  // VERIFY OTP

  Future<bool> verifyOtp(String otp) async {
    if (isVerifyingOtp.value) return false;

    errorMessage.value = '';

    // Demo OTP
    if (otp != '764764') {
      errorMessage.value = 'Invalid OTP. Please try again.';

      return false;
    }

    // Check registration data
    if (pendingName == null ||
        pendingEmail == null ||
        pendingPassword == null ||
        pendingRole == null) {
      errorMessage.value = 'Registration session expired.';
      return false;
    }

    try {
      isVerifyingOtp.value = true;

      final success = await register(
        name: pendingName!,
        email: pendingEmail!,
        password: pendingPassword!,
        role: pendingRole!,
        adminKey: pendingAdminKey ?? '',
      );

      if (!success) return false;

      // Clear temporary registration data
      _clearPendingRegistration();

      otpController.clear();

      return true;
    } finally {
      isVerifyingOtp.value = false;
    }
  }

  // CLEAR PENDING REGISTRATION

  void _clearPendingRegistration() {
    pendingName = null;
    pendingEmail = null;
    pendingPassword = null;
    pendingRole = null;
    pendingAdminKey = null;
  }

  // REGISTER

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
      emailController.clear();
      passwordController.clear();
      isLoading.value = false;
    }
  }

  // LOGIN

  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await loginUser(email: email, password: password);

      user.value = result;
      isAuthenticated.value = true;

      // Remember Email & Password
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
      emailController.clear();
      passwordController.clear();
      isLoading.value = false;
    }
  }

  // LOAD SAVED CREDENTIALS

  void loadSavedCredentials() {
    savedEmail.value = tokenStorage.getEmail() ?? '';

    emailController.text = savedEmail.value;
    passwordController.text = tokenStorage.getPassword() ?? '';

    rememberMe.value = savedEmail.value.isNotEmpty;
  }

  // CHECK REMEMBER ME / AUTHENTICATION

  Future<void> checkRememberMeInit() async {
    if (tokenStorage.hasEmail && tokenStorage.hasPassword) {
      emailController.text = tokenStorage.getEmail() ?? '';
      passwordController.text = tokenStorage.getPassword() ?? '';
    }

    if (tokenStorage.hasToken) {
      await fetchCurrentUser();
    }
  }

  // GET CURRENT USER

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

      // Clear invalid token
      await tokenStorage.clearToken();
    } finally {
      isLoading.value = false;
    }
  }

  // LOGOUT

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

  // DISPOSE

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    emailFocus.dispose();
    passwordFocus.dispose();

    otpController.dispose();

    super.onClose();
  }
}
