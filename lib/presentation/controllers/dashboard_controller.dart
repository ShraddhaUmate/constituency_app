import 'package:get/get.dart';

import '../../data/models/client_model.dart';
import '../../data/models/ward_model.dart';
import '../../domain/repositories/client_repository.dart';

class DashboardController extends GetxController {
  final ClientRepository _repository;
  DashboardController(this._repository);

  static const wardFilters = ['All', 'Positive', 'Neutral', 'Negative'];

  final clients = <ClientModel>[].obs;
  final selectedClient = Rxn<ClientModel>();
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final wardFilter = 'All'.obs;

  /// Wards of the selected client, narrowed by the sentiment filter.
  List<WardModel> get filteredWards {
    final client = selectedClient.value;
    if (client == null) return [];
    if (wardFilter.value == 'All') return client.wards;
    return client.wards
        .where((w) => w.sentiment == wardFilter.value)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadClients();
  }

  Future<void> loadClients() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await _repository.getClients();
      clients.assignAll(result);
      selectedClient.value = result.isNotEmpty ? result.first : null;
    } catch (_) {
      errorMessage.value = 'Could not load clients. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void selectClient(ClientModel client) {
    selectedClient.value = client;
    wardFilter.value = 'All'; // reset filter when the client changes
  }

  void setWardFilter(String filter) => wardFilter.value = filter;
}