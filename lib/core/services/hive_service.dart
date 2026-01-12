import 'package:hive_flutter/hive_flutter.dart';
import '../constants/hive_constants.dart';
import '../../data/models/todo_hive_model.dart';
import '../../data/models/tag_hive_model.dart';
import '../../data/models/subtask_hive_model.dart';
import '../../data/models/location_trigger_hive_model.dart';
import '../../data/models/location_preset_hive_model.dart';

/// Hive 데이터베이스 초기화 및 관리 서비스
///
/// 앱 시작 시 [init] 메서드를 호출하여 Hive를 준비해야 합니다.
/// Box(테이블 개념)의 오픈과 Adapter(변환기) 등록을 담당합니다.
class HiveService {
  /// Hive 초기화 및 필수 설정 수행
  ///
  /// 1. `Hive.initFlutter()`: 플랫폼별 저장소 경로 설정.
  /// 2. `registerAdapter`: 커스텀 객체 저장을 위한 어댑터 등록.
  /// 3. `openBox`: 데이터를 저장할 Box(테이블) 열기.
  static Future<void> init() async {
    await Hive.initFlutter();

    // 1. Adapter 등록 (TypeID 중복 주의)
    Hive.registerAdapter(TodoAdapter());
    Hive.registerAdapter(TagAdapter());
    Hive.registerAdapter(SubtaskAdapter());
    Hive.registerAdapter(LocationTriggerAdapter());
    Hive.registerAdapter(LocationPresetHiveModelAdapter());

    // 2. Box 오픈 (비동기)
    // 앱 전역에서 사용할 Box들을 미리 열어둡니다.
    await Hive.openBox<TodoHiveModel>(HiveConstants.todoBoxName);
    await Hive.openBox<TagHiveModel>(HiveConstants.tagBoxName);
    await Hive.openBox<LocationPresetHiveModel>(
      HiveConstants.locationPresetBoxName,
    );
  }

  /// Todo 데이터가 저장된 Box 접근자
  static Box<TodoHiveModel> get todoBox =>
      Hive.box<TodoHiveModel>(HiveConstants.todoBoxName);

  /// Tag 데이터가 저장된 Box 접근자
  static Box<TagHiveModel> get tagBox =>
      Hive.box<TagHiveModel>(HiveConstants.tagBoxName);
}
