import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/grievance_model.dart';
import '../controllers/sync_queue_controller.dart';
import '../widgets/connectivity_banner.dart';
import '../widgets/sync_status_badge.dart';

class SyncQueueScreen extends GetView<SyncQueueController> {
  const SyncQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sync Queue')),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Expanded(
            child: Obx(() {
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
                        onPressed: controller.loadGrievances,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              final items = controller.grievances.toList();
              if (items.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No grievances saved yet.\n'
                          'Use the Grievance tab to add one.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        _CountChip(
                          label: 'Pending',
                          count: controller.pendingCount,
                          color: AppColors.pending,
                        ),
                        const SizedBox(width: 8),
                        _CountChip(
                          label: 'Synced',
                          count: controller.syncedCount,
                          color: AppColors.resolved,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: items.length,
                      itemBuilder: (context, index) =>
                          _GrievanceCard(grievance: items[index]),
                    ),
                  ),
                  const _SyncButton(),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SyncButton extends GetView<SyncQueueController> {
  const _SyncButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Obx(() {
        final syncing = controller.isSyncing.value;
        final online = controller.isOnline.value;
        final pending = controller.pendingCount;
        final hasFailures = controller.failedMessages.isNotEmpty;
        final enabled = !syncing && online && pending > 0;

        String label;
        if (syncing) {
          label =
          'Syncing ${controller.syncDone.value} of ${controller.syncTotal.value}...';
        } else if (!online) {
          label = 'Offline: connect to sync';
        } else if (pending == 0) {
          label = 'All entries synced';
        } else if (hasFailures) {
          label = 'Retry ($pending pending)';
        } else {
          label = 'Sync Now ($pending)';
        }

        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: enabled ? controller.syncNow : null,
            icon: syncing
                ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : Icon(hasFailures ? Icons.refresh : Icons.sync),
            label: Text(label),
          ),
        );
      }),
    );
  }
}

class _CountChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _CountChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $count'),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      side: BorderSide(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _GrievanceCard extends GetView<SyncQueueController> {
  final GrievanceModel grievance;
  const _GrievanceCard({required this.grievance});

  @override
  Widget build(BuildContext context) {
    final photo = grievance.photoPath;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (photo != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(photo),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image, size: 56),
                  ),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          grievance.citizenName,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      SyncStatusBadge(status: grievance.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${grievance.category} • ${grievance.sentiment}'),
                  Text(
                    '${grievance.clientName} • ${grievance.wardName}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatDateTime(grievance.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Obx(() {
                    final error = controller.failedMessages[grievance.id];
                    if (error == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Failed: $error',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}