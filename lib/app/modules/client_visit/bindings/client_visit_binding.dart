import 'package:get/get.dart';

import '../controllers/client_visit_controller.dart';


class ClientVisitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClientVisitController>(
      () => ClientVisitController(),
    );
  }
}
