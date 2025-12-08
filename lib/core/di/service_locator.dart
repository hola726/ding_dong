import 'package:get_it/get_it.dart';
import '../../data/datasources/tag_local_data_source.dart';
import '../../data/datasources/todo_local_data_source.dart';
import '../../data/repositories/tag_repository_impl.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/repositories/tag_repository.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/tag_usecases.dart';
import '../../domain/usecases/todo_usecases.dart';

/// 전역 Service Locator 인스턴스
final sl = GetIt.instance;

/// 의존성 주입(Dependency Injection) 초기화 함수
///
/// 앱 시작 시([main.dart]) 호출하여
/// DataSource -> Repository -> UseCase -> BLoC 순서로 의존성을 등록합니다.
Future<void> setupServiceLocator() async {
  // ---------------------------------------------------------------------------
  // 1. Data Source (데이터 원천)
  // ---------------------------------------------------------------------------
  // Hive 등의 로컬 DB에 접근하는 객체들
  sl.registerLazySingleton<TodoLocalDataSource>(() => TodoLocalDataSource());
  sl.registerLazySingleton<TagLocalDataSource>(() => TagLocalDataSource());

  // ---------------------------------------------------------------------------
  // 2. Repository (데이터 저장소)
  // ---------------------------------------------------------------------------
  // Domain Interface를 구현하는 Data Layer의 구현체 등록
  sl.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(sl()), // sl()이 TodoLocalDataSource를 주입
  );
  sl.registerLazySingleton<TagRepository>(
    () => TagRepositoryImpl(sl()), // sl()이 TagLocalDataSource를 주입
  );

  // ---------------------------------------------------------------------------
  // 3. Use Case (업무 로직)
  // ---------------------------------------------------------------------------
  // UI(BLoC)에서 호출할 비즈니스 로직

  // Todo UseCases
  sl.registerLazySingleton(() => GetTodoStreamUseCase(sl()));
  sl.registerLazySingleton(() => SaveTodoUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTodoUseCase(sl()));
  sl.registerLazySingleton(() => GetTodosByDateUseCase(sl()));

  // Tag UseCases
  sl.registerLazySingleton(() => GetTagStreamUseCase(sl()));
  sl.registerLazySingleton(() => SaveTagUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTagUseCase(sl()));

  // ---------------------------------------------------------------------------
  // 4. BLoC / Cubit (Presentation Layer)
  // ---------------------------------------------------------------------------
  // 추후 구현 예정: factory로 등록 (매번 새로운 인터스턴스 생성 권장)
  // sl.registerFactory(() => TodoBloc(getTodoStream: sl(), ...));
}
