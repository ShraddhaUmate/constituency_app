import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';

class ClientSelector extends GetView<DashboardController> {
  const ClientSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Obx(() {
        final selectedId = controller.selectedClient.value?.id;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: controller.clients.length,
          itemBuilder: (context, index) {
            final client = controller.clients[index];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(client.name),
                selected: client.id == selectedId,
                onSelected: (_) => controller.selectClient(client),
              ),
            );
          },
        );
      }),
    );
  }
}