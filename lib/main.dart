import 'package:flutter/material.dart';
import 'core/di/service_locator.dart';
import 'core/services/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'presentation/pages/home/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await setupServiceLocator();
  runApp(const DingDongApp());
}

class DingDongApp extends StatelessWidget {
  const DingDongApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DingDong',
      theme: AppTheme.lightTheme, // 오가닉 힐링 테마 적용
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
    );
  }
}
