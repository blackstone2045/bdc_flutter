import 'package:get/get.dart';
import 'package:rola_based_auth/features/auth/presentation/pages/admin_dashboard.dart';
import 'package:rola_based_auth/features/auth/presentation/pages/otp_page.dart';
import 'package:rola_based_auth/features/auth/presentation/pages/user_dashboard.dart';
import 'package:rola_based_auth/main.dart';

import '../../features/auth/presentation/pages/home_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.authGate, page: () => const AuthGate()),
    GetPage(name: AppRoutes.login, page: () => const LoginPage()),
    GetPage(name: AppRoutes.register, page: () => const RegisterPage()),
    GetPage(name: AppRoutes.otp, page: () => const OtpPage()),
    GetPage(name: AppRoutes.userDashboard, page: () => const UserDashboard()),
    GetPage(name: AppRoutes.adminDashboard, page: () => const AdminDashboard()),
    GetPage(name: AppRoutes.home, page: () => const HomePage()),
  ];
}
