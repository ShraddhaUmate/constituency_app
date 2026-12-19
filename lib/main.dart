import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'data/datasources/client_local_datasource.dart';
import 'data/repositories/client_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repo = ClientRepositoryImpl(ClientLocalDataSource());
  final clients = await repo.getClients();
  debugPrint('Loaded ${clients.length} clients, '
      'first: ${clients.first.name}, wards: ${clients.first.wards.length}');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Constituency Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B3A5C),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('Setup OK')),
      ),
    );
  }
}