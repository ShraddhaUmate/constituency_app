import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/client_model.dart';
import '../../data/models/grievance_model.dart';
import '../../data/models/ward_model.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/grievance_repository.dart';

class GrievanceFormController extends GetxController {
  final ClientRepository _clientRepository;
  final GrievanceRepository _grievanceRepository;

  GrievanceFormController(this._clientRepository, this._grievanceRepository);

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
  final isSaving = false.obs;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    _loadClients();
  }

  Future<void> _loadClients() async {
    try {
      clients.assignAll(await _clientRepository.getClients());
    } catch (_) {
      Get.snackbar('Error', 'Could not load clients for the form.');
    }
  }

  void selectClient(ClientModel? client) {
    selectedClient.value = client;
    selectedWard.value = null; // wards differ per client
  }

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

  Future<void> submit() async {
    if (isSaving.value) return; // ignore double taps
    if (!formKey.currentState!.validate()) return;

    final client = selectedClient.value;
    final ward = selectedWard.value;
    final categoryValue = category.value;
    final sentimentValue = sentiment.value;
    if (client == null ||
        ward == null ||
        categoryValue == null ||
        sentimentValue == null) {
      return;
    }

    isSaving.value = true;
    try {
      final grievance = GrievanceModel(
        id: const Uuid().v4(),
        citizenName: nameController.text.trim(),
        mobile: mobileController.text.trim(),
        clientId: client.id,
        clientName: client.name,
        wardId: ward.id,
        wardName: ward.name,
        category: categoryValue,
        sentiment: sentimentValue,
        photoPath: photoPath.value,
        notes: notesController.text.trim(),
        createdAt: DateTime.now(),
      );

      final saved = await _grievanceRepository.save(grievance);
      _resetForm();
      Get.snackbar(
        'Saved on this device',
        'Entry ${saved.id.substring(0, 8)} is waiting to sync.',
      );
    } catch (_) {
      Get.snackbar('Could not save', 'Please try again.');
    } finally {
      isSaving.value = false;
    }
  }

  void _resetForm() {
    formKey.currentState?.reset();
    nameController.clear();
    mobileController.clear();
    notesController.clear();
    selectedClient.value = null;
    selectedWard.value = null;
    category.value = null;
    sentiment.value = null;
    photoPath.value = null;
  }

  @override
  void onClose() {
    nameController.dispose();
    mobileController.dispose();
    notesController.dispose();
    super.onClose();
  }
}