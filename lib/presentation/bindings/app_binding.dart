import 'package:get/get.dart';

import '../../domain/repositories/client_repository.dart';
import '../controllers/grievance_form_controller.dart';
import '../controllers/navigation_controller.dart';
import 'dashboard_binding.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NavigationController());
    DashboardBinding().dependencies();
    Get.lazyPut<GrievanceFormController>(
          () => GrievanceFormController(Get.find<ClientRepository>()),
    );
  }
}