// import 'package:flutter/widgets.dart';
// import 'package:get/get.dart';
//
// import '../../../../app/routes/app_routes.dart';
// import '../../../../core/storage/token_storage.dart';
// import '../../domain/entities/user.dart';
// import '../../domain/usecases/get_current_user.dart';
// import '../../domain/usecases/login_user.dart';
// import '../../domain/usecases/logout_user.dart';
//
// class LoginController extends GetxController {
//   final LoginUser loginUser;
//   final GetCurrentUser getCurrentUser;
//   final LogoutUser logoutUser;
//   final TokenStorage tokenStorage;
//
//   LoginController({
//     required this.loginUser,
//     required this.getCurrentUser,
//     required this.logoutUser,
//     required this.tokenStorage,
//   });
//
//   // Text Controllers
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//
//   // Reactive Variables
//   final Rxn<User> user = Rxn<User>();
//
//   final isLoading = false.obs;
//   final isAuthenticated = false.obs;
//   final errorMessage = ''.obs;
//
//   // Remember Me
//   final rememberMe = false.obs;
//   final savedEmail = ''.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     loadSavedCredentials();
//     checkAuthentication();
//   }
//
//   // LOAD SAVED EMAIL
//   void loadSavedCredentials() {
//     savedEmail.value = tokenStorage.getEmail() ?? '';
//
//     emailController.text = savedEmail.value;
//
//     rememberMe.value = savedEmail.value.isNotEmpty;
//   }
//
//   // LOGIN
//   Future<bool> login({required String email, required String password}) async {
//     if (isLoading.value) return false;
//
//     try {
//       isLoading.value = true;
//       errorMessage.value = '';
//
//       final result = await loginUser(email: email.trim(), password: password);
//
//       user.value = result;
//       isAuthenticated.value = true;
//
//       // Remember Me
//       if (rememberMe.value) {
//         await tokenStorage.saveEmail(email.trim());
//       } else {
//         await tokenStorage.clearEmail();
//       }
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
//   // CHECK AUTHENTICATION
//   Future<void> checkAuthentication() async {
//     if (tokenStorage.hasToken) {
//       await fetchCurrentUser();
//     }
//   }
//
//   // GET CURRENT USER
//   Future<void> fetchCurrentUser() async {
//     try {
//       isLoading.value = true;
//       errorMessage.value = '';
//
//       final result = await getCurrentUser();
//
//       user.value = result;
//       isAuthenticated.value = true;
//     } catch (e) {
//       user.value = null;
//       isAuthenticated.value = false;
//
//       await tokenStorage.clearToken();
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   // LOGOUT
//   Future<void> logout() async {
//     if (isLoading.value) return;
//
//     try {
//       isLoading.value = true;
//       errorMessage.value = '';
//
//       await logoutUser();
//
//       user.value = null;
//       isAuthenticated.value = false;
//
//       Get.offAllNamed(AppRoutes.login);
//     } catch (e) {
//       errorMessage.value = e.toString();
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   @override
//   void onClose() {
//     emailController.dispose();
//     passwordController.dispose();
//
//     super.onClose();
//   }
// }
