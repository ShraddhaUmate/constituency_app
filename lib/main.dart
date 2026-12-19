import 'package:flutter/material.dart';
import 'package:get/get.dart';



import 'presentation/bindings/app_binding.dart';
import 'presentation/screens/main_shell.dart';

void main() {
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
      initialBinding: AppBinding(),
      home: const MainShell(),
    );
  }
}