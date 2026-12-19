import 'package:get/get.dart';

import '../../data/datasources/grievance_local_datasource.dart';
import '../../data/repositories/grievance_repository_impl.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/grievance_repository.dart';
import '../controllers/grievance_form_controller.dart';
import '../controllers/navigation_controller.dart';
import 'dashboard_binding.dart';

import '../controllers/sync_queue_controller.dart';

import '../../core/services/connectivity_service.dart';
import '../../data/datasources/grievance_remote_datasource.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ConnectivityService(), permanent: true);
    Get.put(NavigationController());
    DashboardBinding().dependencies();

    Get.lazyPut<GrievanceRepository>(
          () => GrievanceRepositoryImpl(
        GrievanceLocalDataSource(),
        GrievanceRemoteDataSource(),
      ),
    );
    Get.lazyPut<GrievanceFormController>(
          () => GrievanceFormController(
        Get.find<ClientRepository>(),
        Get.find<GrievanceRepository>(),
      ),
    );
    Get.lazyPut<SyncQueueController>(
          () => SyncQueueController(
        Get.find<GrievanceRepository>(),
        Get.find<ConnectivityService>(),
      ),
    );
  }
}