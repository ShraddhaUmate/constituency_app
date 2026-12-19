import 'package:get/get.dart';

import '../../data/datasources/client_local_datasource.dart';
import '../../data/repositories/client_repository_impl.dart';
import '../../domain/repositories/client_repository.dart';
import '../controllers/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClientRepository>(
          () => ClientRepositoryImpl(ClientLocalDataSource()),
    );
    Get.lazyPut<DashboardController>(
          () => DashboardController(Get.find<ClientRepository>()),
    );
  }
}