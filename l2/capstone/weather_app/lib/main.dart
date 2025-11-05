import 'package:flutter/material.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/presentation/feature/home/page/home_page.dart';
import 'package:weather_app/presentation/resources/strings/app_strings.dart';
import 'package:weather_app/presentation/resources/colors/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDI();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
