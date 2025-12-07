## 1. 아키텍처 패턴 (Architecture)
*   **Clean Architecture + MVVM**
    *   **Layer 구분**:
        *   **Domain**: 엔티티(Entity), 유즈케이스(UseCase), 저장소 인터페이스(Repository Interface). (순수 Dart)
        *   **Data**: 데이터모델(Model), 저장소 구현체(Repository Impl), 데이터소스(DataSource).
        *   **Presentation**: BLoC(ViewModel 역할), UI 위젯.
    *   **Dependency Injection**: `get_it` (계층 간 결합도 낮춤).

## 2. Core Framework
*   **Flutter (Latest Stable)**

## 3. State Management (상태 관리)
*   **BLoC (Business Logic Component)**
    *   Presentation Layer에서 MVVM의 **ViewModel** 역할을 수행.
    *   Event-State 기반으로 View와 로직 분리.

## 4. Local Database (데이터베이스)
*   **Hive**
    *   빠르고 가벼운 NoSQL.

## 5. Essential Packages (기본 패키지)
*   **equatable**: 불변 객체 비교 (Manual implementation helper).
*   **get_it**: Service Locator (Manual Dependency Injection).
*   **flutter_local_notifications**: 알림 처리.
*   **uuid**: 고유 ID 생성.
*   **intl**: 날짜 포맷팅 및 다국어.


## 6. Dev Tools (Quality & Testing)
*   **flutter_lints**: Flutter 공식 권장 린트 규칙.
*   **bloc_test**: BLoC 상태 변화 테스트.
*   **mocktail**: 외부 의존성(DB, API) 모킹(Mocking) 테스트.

## 7. (삭제됨) Routing
*   **Navigator 2.0 (기본)**: GoRouter 없이 Flutter 기본 네비게이팅 사용.
