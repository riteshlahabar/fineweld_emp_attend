import 'package:get/get.dart';
import '../controllers/dashboard_web_controller.dart';

class DashboardWebBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardWebController>(
      () => DashboardWebController(),
    );
  }
}
