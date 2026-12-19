import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../controllers/sync_queue_controller.dart';

class ConnectivityBanner extends GetView<SyncQueueController> {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final online = controller.isOnline.value;
      final color = online ? AppColors.resolved : AppColors.negative;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: color.withValues(alpha: 0.12),
        child: Row(
          children: [
            Icon(
              online ? Icons.wifi : Icons.wifi_off,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                online
                    ? 'Online. Entries can be synced.'
                    : 'Offline. Entries are saved on this device and '
                    'will sync when you are connected.',
                style: TextStyle(color: color, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    });
  }
}