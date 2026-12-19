import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/ward_model.dart';
import '../controllers/dashboard_controller.dart';

class WardSummarySection extends GetView<DashboardController> {
  const WardSummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final client = controller.selectedClient.value;
      if (client == null) return const SizedBox.shrink();

      final selectedFilter = controller.wardFilter.value;
      final wards = controller.filteredWards;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Ward Summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: DashboardController.wardFilters
                  .map(
                    (f) => ChoiceChip(
                  label: Text(f),
                  selected: f == selectedFilter,
                  onSelected: (_) => controller.setWardFilter(f),
                ),
              )
                  .toList(),
            ),
          ),
          if (wards.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No wards match this filter.')),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: wards.length,
              itemBuilder: (context, index) => _WardCard(ward: wards[index]),
            ),
        ],
      );
    });
  }
}

class _WardCard extends StatelessWidget {
  final WardModel ward;
  const _WardCard({required this.ward});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.sentiment(ward.sentiment);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ward.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Chip(
                  label: Text(ward.sentiment),
                  labelStyle: TextStyle(color: color),
                  side: BorderSide(color: color),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${formatNumber(ward.voters)} voters • ${ward.booths} booths',
            ),
            const SizedBox(height: 8),
            Text('Outreach ${ward.outreachPercent}%'),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: ward.outreachPercent / 100,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            Text(
              'Resolved ${ward.resolved}  |  Pending ${ward.pending}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}