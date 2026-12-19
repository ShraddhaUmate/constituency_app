import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/client_model.dart';

class ClientLocalDataSource {
  Future<List<ClientModel>> fetchClients() async {
    // Small delay so the loading state is visible, like a real API call
    await Future.delayed(const Duration(milliseconds: 800));

    final raw = await rootBundle.loadString('assets/data/clients.json');
    final decoded = json.decode(raw) as Map<String, dynamic>;

    return (decoded['clients'] as List)
        .map((c) => ClientModel.fromJson(c as Map<String, dynamic>))
        .toList();
  }
}