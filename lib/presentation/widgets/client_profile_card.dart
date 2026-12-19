import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/formatters.dart';
import '../controllers/dashboard_controller.dart';

class ClientProfileCard extends GetView<DashboardController> {
  const ClientProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final client = controller.selectedClient.value;
      if (client == null) return const SizedBox.shrink();

      return Card(
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                client.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text('${client.constituency} • ${client.region}'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Stat(
                    icon: Icons.how_to_vote,
                    label: 'Total Voters',
                    value: formatNumber(client.totalVoters),
                  ),
                  _Stat(
                    icon: Icons.location_on,
                    label: 'Booths',
                    value: formatNumber(client.totalBooths),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Stat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ],
      ),
    );
  }
}