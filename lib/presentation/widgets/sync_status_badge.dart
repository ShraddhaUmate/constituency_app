import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/grievance_model.dart';

class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;
  const SyncStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isSynced = status == SyncStatus.synced;
    final color = isSynced ? AppColors.resolved : AppColors.pending;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSynced ? Icons.cloud_done : Icons.cloud_upload_outlined,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            isSynced ? 'Synced' : 'Pending Sync',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}