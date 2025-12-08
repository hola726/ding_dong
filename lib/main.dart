import 'package:flutter/material.dart';
import 'core/di/service_locator.dart';
import 'core/services/hive_service.dart';

void main() async {
  // 1. Flutter 엔진과의 바인딩 보장 (비동기 초기화를 위해 필수)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. 외부 서비스 초기화 (Hive, Firebase 등)
  await HiveService.init();

  // 3. 의존성 주입(DI) 설정
  await setupServiceLocator();

  // 4. 앱 실행
  runApp(const DingDongApp());
}

class DingDongApp extends StatelessWidget {
  const DingDongApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DingDong',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // TODO: 추후 라우터 설정 또는 홈 화면 연결
      home: const Scaffold(body: Center(child: Text('DingDong Initialized!'))),
    );
  }
}
