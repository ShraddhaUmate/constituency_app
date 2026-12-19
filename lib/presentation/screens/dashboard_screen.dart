import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/kpi_section.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/client_profile_card.dart';
import '../widgets/client_selector.dart';
import '../widgets/ward_summary_section.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Constituency Dashboard')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 8),
                Text(controller.errorMessage.value!),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: controller.loadClients,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (controller.clients.isEmpty) {
          return const Center(child: Text('No clients available.'));
        }
        return const Column(
          children: [
            ClientSelector(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
        children: [
        ClientProfileCard(),
        KpiSummarySection(),
        WardSummarySection(),
        ],
        ),              ),
            ),
          ],
        );
      }),
    );
  }
}