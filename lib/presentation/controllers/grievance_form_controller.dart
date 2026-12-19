import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/client_model.dart';
import '../../data/models/ward_model.dart';
import '../../domain/repositories/client_repository.dart';

import 'package:image_picker/image_picker.dart';

class GrievanceFormController extends GetxController {
  final ClientRepository _repository;
  GrievanceFormController(this._repository);

  static const categories = [
    'Water Supply',
    'Roads & Potholes',
    'Electricity',
    'Sanitation & Waste',
    'Health',
    'Education',
    'Other',
  ];
  static const sentiments = ['Positive', 'Neutral', 'Negative'];

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final notesController = TextEditingController();

  final clients = <ClientModel>[].obs;
  final selectedClient = Rxn<ClientModel>();
  final selectedWard = Rxn<WardModel>();
  final category = RxnString();
  final sentiment = RxnString();

  final photoPath = RxnString();
  final ImagePicker _picker = ImagePicker();

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (file != null) photoPath.value = file.path;
    } catch (_) {
      Get.snackbar('Photo error', 'Could not get the photo. Please try again.');
    }
  }

  void removePhoto() => photoPath.value = null;

  @override
  void onInit() {
    super.onInit();
    _loadClients();
  }

  Future<void> _loadClients() async {
    try {
      clients.assignAll(await _repository.getClients());
    } catch (_) {
      Get.snackbar('Error', 'Could not load clients for the form.');
    }
  }

  void selectClient(ClientModel? client) {
    selectedClient.value = client;
    selectedWard.value = null; // wards differ per client
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    // Step 6 will save the entry to Hive here.
    Get.snackbar('Form is valid', 'Saving will be added in Step 6.');
  }

  @override
  void onClose() {
    nameController.dispose();
    mobileController.dispose();
    notesController.dispose();
    super.onClose();
  }
}