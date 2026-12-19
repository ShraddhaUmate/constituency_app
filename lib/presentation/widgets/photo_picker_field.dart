import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/grievance_form_controller.dart';

class PhotoPickerField extends GetView<GrievanceFormController> {
  const PhotoPickerField({super.key});

  void _showSourceSheet() {
    Get.bottomSheet(
      SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a photo'),
              onTap: () {
                Get.back();
                controller.pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Get.back();
                controller.pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
      backgroundColor: Get.theme.colorScheme.surface,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final path = controller.photoPath.value;

      if (path == null) {
        return OutlinedButton.icon(
          onPressed: _showSourceSheet,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Attach Photo (optional)'),
        );
      }

      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(path),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton.filled(
              onPressed: controller.removePhoto,
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      );
    });
  }
}