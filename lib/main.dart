import 'package:flutter/material.dart';
import 'package:fablefit/theme.dart';
import 'package:fablefit/widgets/navigation_wrapper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FableFit - Virtual Try-On',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const NavigationWrapper(),
    );
  }
}
