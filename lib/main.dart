import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/di/service_locator.dart';
import 'core/services/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'presentation/pages/home/home_page.dart';

import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('DingDong: Initialization started...');

  try {
    await Future.wait([
      HiveService.init().then((_) => debugPrint('DingDong: Hive initialized')),
      setupServiceLocator().then(
        (_) => debugPrint('DingDong: Service Locator initialized'),
      ),
      initializeDateFormatting(
        'ko_KR',
        null,
      ).then((_) => debugPrint('DingDong: Date formatting initialized')),
    ]);
  } catch (e) {
    debugPrint('DingDong: Initialization error: $e');
  }

  // Status Bar 스타일 (오가닉 테마에 맞게)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // 어두운 아이콘
    ),
  );

  debugPrint('DingDong: Launching app...');
  runApp(const DingDongApp());
}

class DingDongApp extends StatelessWidget {
  const DingDongApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DingDong',
      theme: AppTheme.lightTheme, // 오가닉 힐링 테마 적용
      themeMode: ThemeMode.light, // 다크 모드 미지원 (일관된 오가닉 톤 유지)
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomePage(),
    );
  }
}
