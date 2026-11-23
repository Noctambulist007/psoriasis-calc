# Project Architecture & Coding Pattern Guide

> **Purpose of this document**
> This file is a *generic, reusable blueprint* extracted from an existing Flutter project. It describes the folder structure, layering rules, naming conventions, and file-by-file coding patterns used across the codebase. Any developer — human or AI agent — can follow this document to add a new feature, or bootstrap a brand-new project, in **exactly the same style**, without needing to see the original source again.
>
> Treat every code block below as a **template**. Replace `Xxx` / `xxx` / `XXX` placeholders with your feature's name (e.g. `Team`, `team`, `TEAM`) and it will drop into the existing project with zero style drift.

---

## 1. Tech Stack & Core Libraries

| Concern | Library / Tool |
|---|---|
| Language / Framework | Flutter (Dart) |
| State management | `flutter_riverpod` (`StateNotifier` + `StateNotifierProvider`) |
| Dependency Injection | `get_it` (service locator, manual modules) |
| HTTP client | `dio`, wrapped by a custom `ApiClient` |
| JSON (de)serialization | `freezed` + `json_serializable` (`@freezed`, `.g.dart`, `.freezed.dart`) |
| Local storage | `shared_preferences` |
| Functional-style result | Custom `Result<T>` (freezed union: `success` / `failure`) |
| Error modeling | Custom `Failure` (freezed union of typed exceptions) |
| Routing | Manual `Routes` class + `onGenerateRoute` switch |
| Logging (debug) | `pretty_dio_logger` |
| Push / local notifications | Firebase Messaging, Firebase In-App Messaging, local notification service |
| Realtime | Custom `SocketService` (WebSocket) |

**Golden rule of this codebase: Clean Architecture with strict unidirectional dependency flow:**

```
presentation  →  domain  ←  data
   (UI)         (business rules)   (implementation)
```

- `domain` has **zero** dependency on `data` or `presentation`. It only defines contracts (abstract classes) and plain models.
- `data` implements the domain's abstract repositories/datasources and is the only layer that knows about JSON, Dio, SharedPreferences, etc.
- `presentation` only talks to `domain` (via UseCases), never directly to `data`.
- Wiring between layers happens **only** inside `di/` via `get_it`.

---

## 2. Top-Level Folder Structure

```
lib/
├── core/                     # Cross-cutting, app-wide services (not business logic)
│   └── services/
│       ├── firebase/
│       ├── notification/
│       ├── socket/
│       └── webview/
│
├── data/                     # DATA LAYER — implementation details
│   ├── datasource/
│   │   ├── local/
│   │   │   └── source/               # *_local_data_source_impl.dart
│   │   └── remote/
│   │       ├── api/                  # *_api.dart (abstract) + *_api_impl.dart
│   │       ├── model/
│   │       │   ├── request/<feature>/    # *_request.dart (freezed, outgoing DTOs)
│   │       │   └── response/<feature>/   # *_response.dart (freezed, incoming DTOs)
│   │       ├── service/
│   │       ├── source/               # *_remote_data_source_impl.dart
│   │       └── util/                 # ApiClient, interceptors
│   ├── mapper/<feature>/     # extensions: ResponseDTO -> Domain Model
│   └── repository/
│       ├── source/
│       │   ├── local/         # abstract *_local_data_source.dart contracts
│       │   └── remote/        # abstract *_remote_data_source.dart contracts
│       └── *_repository_impl.dart   # implements domain/repository contract
│
├── di/                        # Dependency injection modules (get_it)
│   ├── cache_module.dart
│   ├── network_module.dart
│   ├── data_source_module.dart
│   ├── repository_module.dart
│   ├── use_case_module.dart
│   └── service_module.dart
│
├── domain/                    # DOMAIN LAYER — pure business logic, no Flutter/IO imports
│   ├── enum/<feature>/        # plain Dart enums
│   ├── model/<feature>/       # plain Dart entity classes (no JSON annotations)
│   ├── repository/            # abstract *_repository.dart contracts
│   ├── usecase/<feature>/     # one class per use case, single `call()` method
│   └── util/                  # Result<T>, Failure (freezed unions)
│
├── presentation/               # PRESENTATION LAYER — Flutter UI
│   ├── common/
│   │   ├── notifier/           # shared notifiers
│   │   ├── provider/           # shared riverpod providers
│   │   ├── state/              # shared ui states
│   │   └── widget/             # shared reusable widgets
│   ├── dialog/
│   ├── screen/<feature>/
│   │   ├── notifier/           # <feature>_notifier.dart + provider.dart
│   │   ├── state/              # <feature>_ui_state.dart (freezed union)
│   │   ├── widget/             # feature-local widgets
│   │   └── <feature>_screen.dart (+ *_detail_screen.dart, etc.)
│   ├── theme/                  # app_theme.dart, color.dart, text_styles.dart, text_theme.dart
│   └── util/                   # routes.dart, utils, toaster.dart
│
├── injection_container.dart    # calls every di/*_module.dart setup function, in order
├── kickoff.dart                # (rename to your app) root MaterialApp widget
└── main.dart                   # app bootstrap / entry point
```

### Naming conventions

| Artifact | File name pattern | Class name pattern |
|---|---|---|
| Domain model | `domain/model/<feature>/<name>.dart` | `Xxx` |
| Domain enum | `domain/enum/<feature>/<name>.dart` | `Xxx` (with `fromString`) |
| Repository contract | `domain/repository/<feature>_repository.dart` | `XxxRepository` (abstract) |
| Use case | `domain/usecase/<feature>/<verb>_<noun>_use_case.dart` | `VerbNounUseCase` |
| Repository impl | `data/repository/<feature>_repository_impl.dart` | `XxxRepositoryImpl` |
| Remote datasource contract | `data/repository/source/remote/<feature>_remote_data_source.dart` | `XxxRemoteDataSource` (abstract) |
| Remote datasource impl | `data/datasource/remote/source/<feature>_remote_data_source_impl.dart` | `XxxRemoteDataSourceImpl` |
| Local datasource contract | `data/repository/source/local/<feature>_local_data_source.dart` | `XxxLocalDataSource` (abstract) |
| Local datasource impl | `data/datasource/local/source/<feature>_local_data_source_impl.dart` | `XxxLocalDataSourceImpl` |
| API contract | `data/datasource/remote/api/<feature>_api.dart` | `XxxApi` (abstract) |
| API impl | `data/datasource/remote/api/<feature>_api_impl.dart` | `XxxApiImpl` |
| Response DTO | `data/datasource/remote/model/response/<feature>/<name>_response.dart` | `XxxResponse` (freezed) |
| Request DTO | `data/datasource/remote/model/request/<feature>/<name>_request.dart` | `XxxRequest` (freezed) |
| Mapper | `data/mapper/<feature>/<name>_response_mapper.dart` | `extension XxxResponseMapper on XxxDataResponse` |
| UI state | `presentation/screen/<feature>/state/<feature>_ui_state.dart` | `XxxUiState` (freezed union) |
| Notifier | `presentation/screen/<feature>/notifier/<feature>_notifier.dart` | `XxxNotifier extends StateNotifier<XxxUiState>` |
| Provider | `presentation/screen/<feature>/notifier/provider.dart` | `xxxNotifierProvider` |
| Screen | `presentation/screen/<feature>/<feature>_screen.dart` | `XxxScreen` |

All files are `snake_case.dart`; all classes are `PascalCase`; all instances/variables are `camelCase`; private fields are prefixed with `_`.

---

## 3. Layer-by-Layer Pattern (with templates)

### 3.1 Domain Layer

#### 3.1.1 Model — plain entity, no annotations, no JSON, no Flutter imports

```dart
// domain/model/<feature>/<name>.dart
class Xxx {
  final int id;
  final String name;
  final String? optionalField;
  final List<SubThing> children;

  const Xxx({
    required this.id,
    required this.name,
    this.optionalField,
    required this.children,
  });
}
```
Rules:
- Immutable (`final` fields, `const` constructor).
- Nested value objects are modeled as their own plain classes in the same file or same folder.
- No `toJson`/`fromJson` here — that belongs to the data layer's DTOs.

#### 3.1.2 Enum

```dart
// domain/enum/<feature>/<name>.dart
enum XxxStatus {
  pending,
  active,
  closed;

  static XxxStatus? fromString(String? value) {
    return XxxStatus.values.where((e) => e.name == value).firstOrNull;
  }
}
```

#### 3.1.3 Repository contract (abstract)

```dart
// domain/repository/<feature>_repository.dart
abstract class XxxRepository {
  Future<List<Xxx>> getAll({required int page, required int limit});
  Future<Xxx> getDetails({required int id});
}
```
Rules:
- Pure interface. Returns/receives **domain models only**, never DTOs.
- Method signatures use named parameters for anything beyond a single obvious argument.

#### 3.1.4 Use case — one class, one public `call()` method

```dart
// domain/usecase/<feature>/get_all_xxx_use_case.dart
import 'package:kickoff/domain/repository/xxx_repository.dart';
import 'package:kickoff/domain/util/failure.dart';
import 'package:kickoff/domain/util/result.dart';

class GetAllXxxUseCase {
  final XxxRepository _xxxRepository;

  GetAllXxxUseCase({required XxxRepository xxxRepository})
      : _xxxRepository = xxxRepository;

  Future<Result<List<Xxx>>> call({required int page, required int limit}) async {
    return await _xxxRepository
        .getAll(page: page, limit: limit)
        .then((items) => Result.success(items))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}
```
Rules:
- Constructor takes the repository (interface type) via named parameter, stored as a private field.
- The callable class exposes only `call(...)`, so consumers use it as `useCase(args)`.
- Always wraps the return in `Result<T>` (success/failure), converting thrown `Failure`s via `.onError`.
- One use case = one distinct business action (no god-usecases with many methods).

#### 3.1.5 Shared `Result<T>` and `Failure` (write once, reuse everywhere)

```dart
// domain/util/result.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kickoff/domain/util/failure.dart';

part 'result.freezed.dart';

@freezed
class Result<T> with _$Result<T> {
  const Result._();
  const factory Result.success(T value) = SuccessResult;
  const factory Result.failure(Failure failure) = FailureResult;
}
```

```dart
// domain/util/failure.dart  (abbreviated — keep one union member per error class you need)
import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

@freezed
class Failure with _$Failure {
  const Failure._();

  const factory Failure.connectionTimeoutException({required String message}) = ConnectionTimeoutException;
  const factory Failure.socketException({required String message}) = SocketException;
  const factory Failure.serverException({required String message, required int statusCode, dynamic data}) = ServerException;
  const factory Failure.serializationException({required String message}) = SerializationException;
  // ...add more as needed

  static Failure mapDioException(Exception exception) { /* map DioException types → Failure */ }
  static Failure mapParsingException(Exception exception) =>
      const Failure.serializationException(message: 'Failed to parse network response to model or vice versa');

  @override
  String get message => when(
        connectionTimeoutException: (m) => m,
        socketException: (m) => m,
        serverException: (m, statusCode, data) => m,
        serializationException: (m) => m,
      );
}
```
Rule: **every network/parsing error in the app funnels through `Failure.mapDioException` / `mapParsingException`**, so UI-facing error messages are consistent.

---

### 3.2 Data Layer

#### 3.2.1 Response DTO (freezed, mirrors API JSON exactly)

```dart
// data/datasource/remote/model/response/<feature>/xxx_response.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kickoff/data/datasource/remote/model/response/pagination/pagination_response.dart';
import 'xxx_data_response.dart';

part 'xxx_response.freezed.dart';
part 'xxx_response.g.dart';

@freezed
abstract class XxxResponse with _$XxxResponse {
  const factory XxxResponse({
    @JsonKey(name: 'success') required bool success,
    @JsonKey(name: 'message') required String message,
    @JsonKey(name: 'data') required List<XxxDataResponse> data,
    @JsonKey(name: 'meta') required PaginationResponse meta,
  }) = _XxxResponse;

  factory XxxResponse.fromJson(Map<String, dynamic> json) => _$XxxResponseFromJson(json);
}
```
Rules:
- Response wrapper mirrors the API envelope (`success`, `message`, `data`, optional `meta`).
- The inner payload is a separate `*DataResponse` class (nested DTOs get their own file too if reused).
- Always `@JsonKey(name: 'snake_case_from_api')` to keep camelCase Dart fields.
- Generated via `part '<file>.freezed.dart'` + `part '<file>.g.dart'` (build_runner).

#### 3.2.2 Request DTO — same idea, for outgoing bodies

```dart
// data/datasource/remote/model/request/<feature>/xxx_request.dart
@freezed
abstract class XxxRequest with _$XxxRequest {
  const factory XxxRequest({
    @JsonKey(name: 'field_name') required String fieldName,
  }) = _XxxRequest;

  factory XxxRequest.fromJson(Map<String, dynamic> json) => _$XxxRequestFromJson(json);
}
```

#### 3.2.3 Mapper — extension converting DTO → Domain model (never the reverse in the same file)

```dart
// data/mapper/<feature>/xxx_response_mapper.dart
import 'package:kickoff/data/datasource/remote/model/response/<feature>/xxx_data_response.dart';
import 'package:kickoff/domain/model/<feature>/xxx.dart';

extension XxxResponseMapper on XxxDataResponse {
  Xxx toXxx() {
    return Xxx(
      id: id,
      name: name,
      optionalField: optionalField,
      children: children.map((e) => e.toChild()).toList(),
    );
  }
}
```
Rule: one extension method `toXxx()` per DTO → model pair. Nested DTOs get their own extension in the same file (`toChild()`, `toLocalizedText()`, etc.) so a single mapper file fully owns a feature's DTO→model graph.

#### 3.2.4 API contract + impl (talks to `ApiClient`, returns **domain models**, not DTOs)

```dart
// data/datasource/remote/api/xxx_api.dart
abstract class XxxApi {
  Future<List<Xxx>> getAll({required int page, required int limit});
  Future<Xxx> getDetails({required int id});
}
```

```dart
// data/datasource/remote/api/xxx_api_impl.dart
class XxxApiImpl extends XxxApi {
  final ApiClient _client;
  static const getAllUrl = 'xxx';
  static const getDetailsUrl = 'xxx';

  XxxApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<Xxx>> getAll({required int page, required int limit}) async {
    try {
      final response = await _client.get<JSONObject, XxxResponse>(
        path: getAllUrl,
        queryParameters: {'page': page.toString(), 'limit': limit.toString()},
        converter: (json) => XxxResponse.fromJson(json),
      );
      return response.data.map((e) => e.toXxx()).toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Xxx> getDetails({required int id}) async {
    try {
      final response = await _client.get<JSONObject, XxxDetailResponse>(
        path: '$getDetailsUrl/$id/details',
        converter: (json) => XxxDetailResponse.fromJson(json),
      );
      return response.data.toXxx();
    } catch (e) {
      rethrow;
    }
  }
}
```
Rules:
- URL path segments are `static const` fields on the impl class.
- Every call: `_client.get/post/put/patch/delete<JSONObject, ResponseType>(path:..., converter: (json) => ResponseType.fromJson(json))`.
- `try { ... } catch (e) { rethrow; }` — exceptions are converted centrally inside `ApiClient`, not here.
- The API layer returns **domain models** (mapping happens right here via the mapper extension) so everything downstream of `Api` only ever sees `domain/model` types.

#### 3.2.5 Shared `ApiClient` (write once)

```dart
// data/datasource/remote/util/api_client.dart
typedef JSONObject = Map<String, dynamic>;
typedef Converter<T, R> = R Function(T response);

class ApiClient {
  final Dio _client;
  ApiClient({required Dio client}) : _client = client;

  Future<R> get<T, R>({required String path, Map<String,dynamic>? queryParameters, required Converter<T,R> converter}) {
    return _mapException<T, R>(
      method: () => _client.get(path, queryParameters: queryParameters),
      converter: converter,
    );
  }
  // post / put / patch / delete / putMultipart / head follow the same shape

  Future<R> _mapException<T, R>({required HttpLibraryMethod<T> method, required Converter<T, R> converter}) async {
    Response<T> response;
    try {
      response = await method();
    } on Exception catch (exception) {
      throw Failure.mapDioException(exception);
    }
    try {
      return converter(response.data as T);
    } on Exception catch (exception) {
      throw Failure.mapParsingException(exception);
    }
  }
}
```
Rule: **all HTTP + parsing error handling lives in exactly one place.** Feature APIs never write their own try/catch translation logic beyond `rethrow`.

#### 3.2.6 Remote datasource contract + impl (thin passthrough to Api)

```dart
// data/repository/source/remote/xxx_remote_data_source.dart
abstract class XxxRemoteDataSource {
  Future<List<Xxx>> getAll({required int page, required int limit});
  Future<Xxx> getDetails({required int id});
}
```
```dart
// data/datasource/remote/source/xxx_remote_data_source_impl.dart
class XxxRemoteDataSourceImpl extends XxxRemoteDataSource {
  final XxxApi _xxxApi;
  XxxRemoteDataSourceImpl({required XxxApi xxxApi}) : _xxxApi = xxxApi;

  @override
  Future<List<Xxx>> getAll({required int page, required int limit}) =>
      _xxxApi.getAll(page: page, limit: limit);

  @override
  Future<Xxx> getDetails({required int id}) => _xxxApi.getDetails(id: id);
}
```
Rule: the datasource layer exists as a seam for swapping/mocking the transport (`Api`) independent of the `Repository`. It rarely adds logic — it just forwards calls.

#### 3.2.7 Local datasource (SharedPreferences-backed) contract + impl

```dart
// data/repository/source/local/xxx_local_data_source.dart
abstract class XxxLocalDataSource {
  String getValue();
  Future<void> saveValue(String value);
  Future<void> clear();
}
```
```dart
// data/datasource/local/source/xxx_local_data_source_impl.dart
class XxxLocalDataSourceImpl extends XxxLocalDataSource {
  final SharedPreferences _sharedPref;
  static const _key = 'xxx_key';

  XxxLocalDataSourceImpl({required SharedPreferences sharedPref}) : _sharedPref = sharedPref;

  @override
  String getValue() => _sharedPref.getString(_key) ?? '';

  @override
  Future<void> saveValue(String value) async => _sharedPref.setString(_key, value);

  @override
  Future<void> clear() async => _sharedPref.remove(_key);
}
```
Rule: storage keys are `static const` private fields on the impl class.

#### 3.2.8 Repository impl (glues remote + local datasources; implements the domain contract)

```dart
// data/repository/xxx_repository_impl.dart
class XxxRepositoryImpl implements XxxRepository {
  final XxxRemoteDataSource xxxRemoteDataSource;
  // final XxxLocalDataSource xxxLocalDataSource; // add if caching/local is needed

  XxxRepositoryImpl({required this.xxxRemoteDataSource});

  @override
  Future<List<Xxx>> getAll({required int page, required int limit}) async {
    return await xxxRemoteDataSource.getAll(page: page, limit: limit);
  }

  @override
  Future<Xxx> getDetails({required int id}) async {
    return await xxxRemoteDataSource.getDetails(id: id);
  }
}
```
Rule: this is the **only** class allowed to combine multiple datasources (e.g. "try cache, else network"). Business/orchestration logic beyond that belongs in the UseCase, not here.

---

### 3.3 Dependency Injection (`di/`)

Six modules, always wired in this exact order from `injection_container.dart`:

```dart
// injection_container.dart
final GetIt getIt = GetIt.instance;

Future<void> setup() async {
  await setUpCacheModule();        // 1. SharedPreferences (async singleton)
  await getIt.allReady();          // wait for cache before anything else
  await setUpNetworkModule();      // 2. Dio, interceptors, ApiClient, *Api
  await setUpDataSourceModule();   // 3. *LocalDataSource, *RemoteDataSource
  await setUpRepositoryModule();   // 4. *Repository
  await setUpUseCaseModule();      // 5. *UseCase
  await setUpServiceModule();      // 6. app-level services (push, sockets, schedulers)
}
```

Per-feature registration pattern (repeat for each new feature):

```dart
// di/data_source_module.dart
getIt.registerLazySingleton<XxxRemoteDataSource>(
  () => XxxRemoteDataSourceImpl(xxxApi: getIt()),
);

// di/network_module.dart
getIt.registerLazySingleton<XxxApi>(() => XxxApiImpl(client: getIt()));

// di/repository_module.dart
getIt.registerLazySingleton<XxxRepository>(
  () => XxxRepositoryImpl(xxxRemoteDataSource: getIt()),
);

// di/use_case_module.dart
Future<void> setUpXxxUseCaseModule() async {
  getIt.registerLazySingleton(() => GetAllXxxUseCase(xxxRepository: getIt()));
  getIt.registerLazySingleton(() => GetXxxDetailsUseCase(xxxRepository: getIt()));
}
```
Rules:
- Always register **against the abstract type** (`registerLazySingleton<XxxRepository>(...)`), never the concrete impl type — this is what makes layers swappable/testable.
- Use `registerSingletonAsync` only for things requiring async init (e.g. `SharedPreferences`), and gate dependents behind `getIt.isReady<T>()`.
- Group each feature's registrations into its own `setUpXxxUseCaseModule()` function, called from the umbrella `setUpUseCaseModule()`.

---

### 3.4 Presentation Layer

#### 3.4.1 UI State — freezed union, one variant per screen state

```dart
// presentation/screen/<feature>/state/xxx_ui_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'xxx_ui_state.freezed.dart';

@freezed
class XxxUiState with _$XxxUiState {
  const factory XxxUiState.initial() = InitialState;
  const factory XxxUiState.loading() = LoadingState;
  const factory XxxUiState.success({
    required List<Xxx> items,
    @Default(true) bool hasMore,
  }) = SuccessState;
  const factory XxxUiState.error(String message) = ErrorState;
}
```
Rule: state names are always `initial / loading / success(...) / error(message)`. Add extra `successXxxDetail(...)`-style variants for secondary screens sharing the same notifier, rather than creating parallel state files, when it's the same feature area.

#### 3.4.2 Notifier — owns all screen business orchestration; talks only to UseCases via `getIt`

```dart
// presentation/screen/<feature>/notifier/xxx_notifier.dart
class XxxNotifier extends StateNotifier<XxxUiState> {
  int _currentPage = 1;
  bool _hasMore = true;
  List<Xxx> _allItems = [];

  XxxNotifier() : super(const XxxUiState.loading()) {
    _init();
  }

  Future<void> _init() async {
    await getAll();
  }

  Future<void> getAll({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _allItems = [];
    }
    state = const XxxUiState.loading();

    final useCase = getIt<GetAllXxxUseCase>();
    final result = await useCase(page: _currentPage, limit: 10);

    state = result.when(
      success: (items) {
        _allItems = items;
        _hasMore = items.length >= 10;
        return XxxUiState.success(items: _allItems, hasMore: _hasMore);
      },
      failure: (failure) => XxxUiState.error(failure.message),
    );
  }
}
```
Rules:
- Notifier constructor takes **no repository/usecase params** — it resolves them lazily via `getIt<T>()` inside each method (keeps provider construction trivial).
- Pagination/local caching state (`_currentPage`, `_hasMore`, accumulated lists) lives as private fields on the notifier.
- Every async action follows: set `loading` → call usecase → `result.when(success: ..., failure: ...)` → set new `state`.
- Never call `Api`/`Repository`/`DataSource` directly from a notifier — only UseCases.

#### 3.4.3 Provider

```dart
// presentation/screen/<feature>/notifier/provider.dart
typedef XxxNotifierProvider = StateNotifierProvider<XxxNotifier, XxxUiState>;

final XxxNotifierProvider xxxNotifierProvider = StateNotifierProvider(
  (ref) => XxxNotifier(),
);
```

#### 3.4.4 Screen — `ConsumerStatefulWidget`, watches the provider, switches on the state union

```dart
// presentation/screen/<feature>/xxx_screen.dart
class XxxScreen extends ConsumerStatefulWidget {
  const XxxScreen({super.key});
  @override
  ConsumerState<XxxScreen> createState() => _XxxScreenState();
}

class _XxxScreenState extends ConsumerState<XxxScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(xxxNotifierProvider);

    return Scaffold(
      body: switch (state) {
        InitialState() || LoadingState() => const _LoadingView(),
        SuccessState(:final items, :final hasMore) => _ContentView(items: items, hasMore: hasMore),
        ErrorState(:final message) => _ErrorView(message: message),
      },
    );
  }
}
```
Rules:
- Screens are `ConsumerStatefulWidget` when they need local controllers (scroll/search/animation) — otherwise `ConsumerWidget`.
- All data fetching triggers (`ref.read(xxxNotifierProvider.notifier).xxx(...)`) happen from lifecycle callbacks (`initState`, scroll listeners) or user interaction — never inside `build`.
- Reusable pieces used across ≥2 features go in `presentation/common/widget/`; feature-only widgets go in `presentation/screen/<feature>/widget/`.

#### 3.4.5 Routing

```dart
// presentation/util/routes.dart
class Routes {
  static const String xxx = 'xxx';
  // ...

  static PageRoute generateRoutes(RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) {
        switch (settings.name) {
          case xxx:
            return const XxxScreen();
          // ...
          default:
            return const MainScreen();
        }
      },
    );
  }
}
```
Rule: route names are `static const String` constants on a single `Routes` class; new screens add one `case` line plus one constant — no route classes per feature.

#### 3.4.6 Theming

- `presentation/theme/color.dart`: all colors as `static const Color` on an `AppColors` class, grouped by semantic role (`primarySurface*`, `secondaryText*`, etc.) using a `role + variant` naming scheme (`Default/Lighter/Darker/Subtitle`).
- `presentation/theme/text_styles.dart` / `text_theme.dart`: typography scale.
- `presentation/theme/app_theme.dart`: assembles the above into a `ThemeData` (`AppTheme.light`).
- Never hardcode a `Color(0xFF...)` inside a screen/widget — always reference `AppColors.*`.

---

## 4. End-to-End Checklist: Adding a New Feature "Xxx"

Follow this exact order when an agent needs to add a new feature to the project:

1. **Domain**
   - [ ] `domain/model/xxx/xxx.dart` — plain entity.
   - [ ] `domain/enum/xxx/*.dart` — if any status/category enums are needed.
   - [ ] `domain/repository/xxx_repository.dart` — abstract contract.
   - [ ] `domain/usecase/xxx/<verb>_xxx_use_case.dart` — one per action, returns `Result<T>`.
2. **Data**
   - [ ] `data/datasource/remote/model/response/xxx/xxx_response.dart` (+ nested `*_data_response.dart`) — freezed DTOs mirroring the API.
   - [ ] `data/datasource/remote/model/request/xxx/xxx_request.dart` — if the feature POSTs/PUTs data.
   - [ ] `data/mapper/xxx/xxx_response_mapper.dart` — `extension` DTO → domain model.
   - [ ] `data/datasource/remote/api/xxx_api.dart` (abstract) + `xxx_api_impl.dart` — calls `ApiClient`, returns domain models via the mapper.
   - [ ] `data/repository/source/remote/xxx_remote_data_source.dart` (abstract) + `data/datasource/remote/source/xxx_remote_data_source_impl.dart` — thin passthrough to the Api.
   - [ ] (optional) local datasource contract + impl if caching/local persistence is required.
   - [ ] `data/repository/xxx_repository_impl.dart` — implements the domain contract, combines datasources.
3. **DI**
   - [ ] Register `XxxApi` in `network_module.dart`.
   - [ ] Register `XxxRemoteDataSource` (and local, if any) in `data_source_module.dart`.
   - [ ] Register `XxxRepository` in `repository_module.dart`.
   - [ ] Register every `*UseCase` in a new `setUpXxxUseCaseModule()` inside `use_case_module.dart`, called from `setUpUseCaseModule()`.
4. **Presentation**
   - [ ] `presentation/screen/xxx/state/xxx_ui_state.dart` — freezed union (`initial/loading/success/error`).
   - [ ] `presentation/screen/xxx/notifier/xxx_notifier.dart` — resolves usecases via `getIt`, orchestrates state transitions.
   - [ ] `presentation/screen/xxx/notifier/provider.dart` — `StateNotifierProvider`.
   - [ ] `presentation/screen/xxx/xxx_screen.dart` (+ detail screens, `widget/` subfolder as needed).
   - [ ] Add a route constant + `case` entry in `presentation/util/routes.dart`.
5. **Codegen**
   - [ ] Run the freezed/json_serializable build step (e.g. `dart run build_runner build --delete-conflicting-outputs`) to generate `*.freezed.dart` / `*.g.dart` for every new `@freezed` class.

---

## 5. Non-Negotiable Rules Summary (for an AI agent to self-check against)

1. `domain/` never imports anything from `data/` or `presentation/`, and never imports Flutter/Dio/SharedPreferences packages.
2. DTOs (`*Request`/`*Response`) only exist in `data/`. Domain models only exist in `domain/model/`. A screen/widget must never reference a `*Response` type.
3. Conversion between DTO and domain model happens **only** inside `data/mapper/**` extension methods named `toXxx()`.
4. Every use case is a single-purpose class with one public `call()` method and returns `Result<T>`.
5. Every repository/datasource/API is defined as an **abstract contract** in one location and implemented in exactly one `*Impl` class elsewhere; DI always binds against the abstract type.
6. All HTTP calls go through the shared `ApiClient`; no feature-specific try/catch translates Dio errors — that's centralized in `Failure.mapDioException`.
7. Notifiers resolve dependencies lazily through `getIt<T>()`; they are never constructed with injected constructor params by the provider.
8. UI state is always a closed `freezed` union with at least `initial/loading/success/error` members; screens branch on it exhaustively (`switch`/`when`).
9. Folder layout for a feature is symmetric across all four layers (`domain/model/<feature>`, `domain/usecase/<feature>`, `data/mapper/<feature>`, `presentation/screen/<feature>`, etc.) — the feature name is the folder key that ties everything together.
10. Naming is mechanical and predictable (see §2 naming table) so a new feature can be scaffolded by pattern-matching an existing one (e.g. copy the `team` feature's file set and rename).

---

## 6. How an AI Agent Should Use This Document

When asked to add a feature to this codebase (or a new codebase that should follow the same conventions):

1. Identify the feature noun (e.g. `Xxx`) and confirm the API contract (endpoint paths, request/response JSON shape).
2. Scaffold files bottom-up: domain model → domain repository contract → domain usecases → data DTOs → data mapper → data API → data datasource → data repository impl → DI registrations → presentation state → presentation notifier/provider → presentation screen → route.
3. Reuse the shared primitives as-is: `Result<T>`, `Failure`, `ApiClient`, `AppColors`/theme, `Routes` class — do not reinvent them per feature.
4. Match naming exactly per §2's table so grep/find-based navigation stays predictable across the whole codebase.
5. After adding any `@freezed` class, remember codegen (`build_runner`) is required before the file compiles.
