import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../controllers/dashboard_controller.dart';
import 'kpi_card.dart';

class KpiSummarySection extends GetView<DashboardController> {
  const KpiSummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final client = controller.selectedClient.value;
      if (client == null) return const SizedBox.shrink();

      final total = client.totalGrievances;
      final resolvedShare =
      total == 0 ? 0.0 : client.grievancesResolved / total;
      final s = client.sentiment;

      return Column(
        children: [
          KpiCard(
            title: 'Voter Outreach',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${client.voterOutreachPercent}%',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: client.voterOutreachPercent / 100,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          KpiCard(
            title: 'Grievances: Resolved vs Pending',
            child: Column(
              children: [
                Row(
                  children: [
                    _Count(
                      label: 'Resolved',
                      value: formatNumber(client.grievancesResolved),
                      color: AppColors.resolved,
                    ),
                    _Count(
                      label: 'Pending',
                      value: formatNumber(client.grievancesPending),
                      color: AppColors.pending,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: resolvedShare,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: AppColors.resolved,
                  backgroundColor: AppColors.pending.withValues(alpha: 0.25),                ),
              ],
            ),
          ),
          KpiCard(
            title: 'Sentiment Breakdown',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        Expanded(
                          flex: s.positive,
                          child: const ColoredBox(color: AppColors.positive),
                        ),
                        Expanded(
                          flex: s.neutral,
                          child: const ColoredBox(color: AppColors.neutral),
                        ),
                        Expanded(
                          flex: s.negative,
                          child: const ColoredBox(color: AppColors.negative),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _Legend(
                      color: AppColors.positive,
                      text: 'Positive ${s.positive}%',
                    ),
                    _Legend(
                      color: AppColors.neutral,
                      text: 'Neutral ${s.neutral}%',
                    ),
                    _Legend(
                      color: AppColors.negative,
                      text: 'Negative ${s.negative}%',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _Count extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Count({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;

  const _Legend({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text),
      ],
    );
  }
}