import 'package:get_it/get_it.dart';
import '../../data/datasources/tag_local_data_source.dart';
import '../../data/datasources/todo_local_data_source.dart';
import '../../data/repositories/tag_repository_impl.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/repositories/tag_repository.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/tag_usecases.dart';
import '../../domain/usecases/complete_todo_usecase.dart';
import '../../domain/usecases/todo_usecases.dart';
import '../../presentation/blocs/todo/todo_bloc.dart';
import '../../presentation/blocs/tag/tag_bloc.dart';
import '../services/notification_service.dart';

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

  // Notification Service
  sl.registerLazySingleton<NotificationService>(() => NotificationService());
  await sl<NotificationService>().init();

  // ---------------------------------------------------------------------------
  // 3. Use Case (업무 로직)
  // ---------------------------------------------------------------------------
  // UI(BLoC)에서 호출할 비즈니스 로직

  // Todo UseCases
  sl.registerLazySingleton(() => GetTodoStreamUseCase(sl()));
  sl.registerLazySingleton(
    () => SaveTodoUseCase(sl(), sl()),
  ); // Repo, NotiService
  sl.registerLazySingleton(
    () => DeleteTodoUseCase(sl(), sl()),
  ); // Repo, NotiService
  sl.registerLazySingleton(() => GetTodosByDateUseCase(sl()));
  sl.registerLazySingleton(
    () => CompleteTodoUseCase(sl()),
  ); // SaveTodoUseCase 의존성 주입

  // Tag UseCases
  sl.registerLazySingleton(() => GetTagStreamUseCase(sl()));
  sl.registerLazySingleton(() => SaveTagUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTagUseCase(sl(), sl()));

  // ---------------------------------------------------------------------------
  // 4. BLoC / Cubit (Presentation Layer)
  // ---------------------------------------------------------------------------
  // Bloc은 상태를 가지므로 매번 새로운 인스턴스를 생성해야 합니다 (registerFactory).
  sl.registerFactory(
    () => TodoBloc(
      getTodoStream: sl(),
      saveTodo: sl(),
      deleteTodo: sl(),
      completeTodo: sl(), // 추가
      notificationService: sl(),
    ),
  );

  sl.registerFactory(
    () => TagBloc(getTags: sl(), saveTag: sl(), deleteTag: sl()),
  );
}
