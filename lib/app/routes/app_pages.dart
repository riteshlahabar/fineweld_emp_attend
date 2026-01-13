import 'package:get/get.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/client_visit/bindings/client_visit_binding.dart';
import '../modules/client_visit/views/client_visit_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';


part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.AUTH;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.CLIENT_VISIT,
      page: () => const ClientVisitPopup(),
      binding: ClientVisitBinding(),
    ),
    GetPage(
      name: _Paths.AUTH,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),       
  ];
}
