---
name: API Integration
description: HTTP client setup, request/response handling, serialization, authentication, and error handling for REST APIs
version: 1.0.0
---

# API Integration

Complete guide for integrating REST APIs in Flutter Clean Architecture: HTTP client setup, serialization, authentication, error handling, and best practices.

## Core Setup

### Dependencies

```yaml
dependencies:
  dio: ^5.4.0              # HTTP client
  json_annotation: ^4.8.1  # JSON serialization annotations
  retrofit: ^4.0.3         # Type-safe API client

dev_dependencies:
  build_runner: ^2.4.7
  json_serializable: ^6.7.1
  retrofit_generator: ^8.0.6
```

---

## Architecture Pattern

### Layer Structure

```
lib/
├── domain/
│   ├── model/
│   │   └── user.dart              # Domain model (pure Dart)
│   └── repository/
│       └── user_repository.dart    # Interface (abstract)
│
├── data/
│   ├── datasource/
│   │   ├── remote/
│   │   │   ├── api/
│   │   │   │   └── user_api.dart           # Retrofit API client
│   │   │   ├── dto/
│   │   │   │   ├── user_dto.dart           # JSON models
│   │   │   │   └── user_response_dto.dart
│   │   │   └── mapper/
│   │   │       └── user_dto_mapper.dart    # DTO → Domain
│   │   └── user_remote_datasource.dart     # Interface
│   └── repository/
│       └── user_repository_impl.dart       # Implements domain interface
│
└── core/
    ├── network/
    │   ├── dio_client.dart         # Dio configuration
    │   ├── api_endpoints.dart      # Base URLs
    │   └── interceptors/
    │       ├── auth_interceptor.dart
    │       └── logging_interceptor.dart
    └── error/
        └── api_error_handler.dart  # HTTP error → AppError
```

---

## Dio Setup

### Basic Configuration

```dart
// core/network/dio_client.dart
import 'package:dio/dio.dart';

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.addAll([
      AuthInterceptor(),
      LoggingInterceptor(),
    ]);
  }

  Dio get dio => _dio;
}
```

### API Endpoints

```dart
// core/network/api_endpoints.dart
abstract class ApiEndpoints {
  // Base URL
  static const String baseUrl = 'https://api.example.com';

  // API version
  static const String apiVersion = '/v1';

  // Endpoints
  static const String users = '$apiVersion/users';
  static const String login = '$apiVersion/auth/login';
  static const String refresh = '$apiVersion/auth/refresh';
  static const String todos = '$apiVersion/todos';

  // With parameters
  static String userById(String id) => '$users/$id';
  static String todoById(String id) => '$todos/$id';
}
```

---

## Interceptors

### Authentication Interceptor

```dart
// core/network/interceptors/auth_interceptor.dart
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;

  AuthInterceptor(this._tokenStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Get token from storage
    final token = await _tokenStorage.getAccessToken();

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401) {
      try {
        // Try to refresh token
        final newToken = await _refreshToken();

        if (newToken != null) {
          // Retry original request with new token
          final options = err.requestOptions;
          options.headers['Authorization'] = 'Bearer $newToken';

          final response = await Dio().request(
            options.path,
            options: Options(
              method: options.method,
              headers: options.headers,
            ),
            data: options.data,
            queryParameters: options.queryParameters,
          );

          return handler.resolve(response);
        }
      } catch (e) {
        // Refresh failed, logout user
        await _tokenStorage.clear();
        return handler.reject(err);
      }
    }

    handler.next(err);
  }

  Future<String?> _refreshToken() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null) return null;

    try {
      final response = await Dio().post(
        '${ApiEndpoints.baseUrl}${ApiEndpoints.refresh}',
        data: {'refresh_token': refreshToken},
      );

      final newAccessToken = response.data['access_token'] as String;
      final newRefreshToken = response.data['refresh_token'] as String;

      await _tokenStorage.saveAccessToken(newAccessToken);
      await _tokenStorage.saveRefreshToken(newRefreshToken);

      return newAccessToken;
    } catch (e) {
      return null;
    }
  }
}
```

### Logging Interceptor

```dart
// core/network/interceptors/logging_interceptor.dart
import 'package:dio/dio.dart';
import 'dart:developer' as developer;

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '→ ${options.method} ${options.path}',
      name: 'HTTP Request',
    );
    developer.log('Headers: ${options.headers}', name: 'HTTP Request');
    if (options.data != null) {
      developer.log('Body: ${options.data}', name: 'HTTP Request');
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '← ${response.statusCode} ${response.requestOptions.path}',
      name: 'HTTP Response',
    );
    developer.log('Data: ${response.data}', name: 'HTTP Response');

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '✗ ${err.response?.statusCode} ${err.requestOptions.path}',
      name: 'HTTP Error',
      error: err.message,
    );

    handler.next(err);
  }
}
```

---

## Retrofit API Client

### API Definition

```dart
// data/datasource/remote/api/user_api.dart
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'user_api.g.dart';

@RestApi()
abstract class UserApi {
  factory UserApi(Dio dio) = _UserApi;

  @GET('/users')
  Future<List<UserResponseDto>> getUsers();

  @GET('/users/{id}')
  Future<UserResponseDto> getUserById(@Path('id') String id);

  @POST('/users')
  Future<UserResponseDto> createUser(@Body() CreateUserRequestDto request);

  @PUT('/users/{id}')
  Future<UserResponseDto> updateUser(
    @Path('id') String id,
    @Body() UpdateUserRequestDto request,
  );

  @DELETE('/users/{id}')
  Future<void> deleteUser(@Path('id') String id);

  @GET('/users/search')
  Future<List<UserResponseDto>> searchUsers(
    @Query('q') String query,
    @Query('page') int page,
    @Query('limit') int limit,
  );
}
```

### Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## DTOs (Data Transfer Objects)

### Response DTO

```dart
// data/datasource/remote/dto/user_response_dto.dart
import 'package:json_annotation/json_annotation.dart';

part 'user_response_dto.g.dart';

@JsonSerializable()
class UserResponseDto {
  final String id;
  final String name;
  final String email;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  UserResponseDto({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.updatedAt,
  });

  factory UserResponseDto.fromJson(Map<String, dynamic> json) =>
      _$UserResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UserResponseDtoToJson(this);
}
```

### Request DTO

```dart
// data/datasource/remote/dto/create_user_request_dto.dart
import 'package:json_annotation/json_annotation.dart';

part 'create_user_request_dto.g.dart';

@JsonSerializable()
class CreateUserRequestDto {
  final String name;
  final String email;
  final String password;

  CreateUserRequestDto({
    required this.name,
    required this.email,
    required this.password,
  });

  factory CreateUserRequestDto.fromJson(Map<String, dynamic> json) =>
      _$CreateUserRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserRequestDtoToJson(this);
}
```

---

## Mappers

### DTO to Domain

```dart
// data/datasource/remote/mapper/user_dto_mapper.dart
import '../dto/user_response_dto.dart';
import '../../../../domain/model/user.dart';

extension UserResponseDtoMapper on UserResponseDto {
  User toDomain() {
    return User(
      id: id,
      name: name,
      email: email,
      createdAt: DateTime.parse(createdAt),
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
    );
  }
}

extension UserListDtoMapper on List<UserResponseDto> {
  List<User> toDomain() {
    return map((dto) => dto.toDomain()).toList();
  }
}
```

### Domain to DTO

```dart
extension UserToRequestDto on CreateUserParams {
  CreateUserRequestDto toDto() {
    return CreateUserRequestDto(
      name: name,
      email: email,
      password: password,
    );
  }
}
```

---

## Remote DataSource

### Interface

```dart
// data/datasource/user_remote_datasource.dart
import 'remote/dto/user_response_dto.dart';

abstract interface class UserRemoteDataSource {
  Future<List<UserResponseDto>> getUsers();
  Future<UserResponseDto> getUserById(String id);
  Future<UserResponseDto> createUser(CreateUserRequestDto request);
  Future<UserResponseDto> updateUser(String id, UpdateUserRequestDto request);
  Future<void> deleteUser(String id);
}
```

### Implementation

```dart
// data/datasource/user_remote_datasource_impl.dart
import 'remote/api/user_api.dart';
import 'remote/dto/user_response_dto.dart';

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final UserApi _api;

  UserRemoteDataSourceImpl(this._api);

  @override
  Future<List<UserResponseDto>> getUsers() async {
    return _api.getUsers();
  }

  @override
  Future<UserResponseDto> getUserById(String id) async {
    return _api.getUserById(id);
  }

  @override
  Future<UserResponseDto> createUser(CreateUserRequestDto request) async {
    return _api.createUser(request);
  }

  @override
  Future<UserResponseDto> updateUser(
    String id,
    UpdateUserRequestDto request,
  ) async {
    return _api.updateUser(id, request);
  }

  @override
  Future<void> deleteUser(String id) async {
    return _api.deleteUser(id);
  }
}
```

---

## Repository Implementation

```dart
// data/repository/user_repository_impl.dart
import '../../domain/model/user.dart';
import '../../domain/repository/user_repository.dart';
import '../../core/error/app_error.dart';
import '../../core/error/result.dart';
import '../datasource/user_remote_datasource.dart';
import '../datasource/remote/mapper/user_dto_mapper.dart';
import 'package:dio/dio.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;

  UserRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<List<User>, AppError>> getUsers() async {
    try {
      final dtos = await _remoteDataSource.getUsers();
      final users = dtos.toDomain();
      return Result.success(users);
    } on DioException catch (e) {
      return Result.failure(_handleDioError(e));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }

  @override
  Future<Result<User, AppError>> getUserById(String id) async {
    try {
      final dto = await _remoteDataSource.getUserById(id);
      return Result.success(dto.toDomain());
    } on DioException catch (e) {
      return Result.failure(_handleDioError(e));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }

  @override
  Future<Result<void, AppError>> createUser(CreateUserParams params) async {
    try {
      await _remoteDataSource.createUser(params.toDto());
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_handleDioError(e));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }

  AppError _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppError.network('Request timeout');

      case DioExceptionType.badResponse:
        return _handleHttpError(error.response);

      case DioExceptionType.cancel:
        return AppError.unknown('Request cancelled');

      case DioExceptionType.connectionError:
        return AppError.network('No internet connection');

      default:
        return AppError.unknown('Network error: ${error.message}');
    }
  }

  AppError _handleHttpError(Response? response) {
    if (response == null) {
      return AppError.network('No response from server');
    }

    switch (response.statusCode) {
      case 400:
        return AppError.validation(_extractErrorMessage(response));
      case 401:
        return AppError.unauthorized('Unauthorized');
      case 403:
        return AppError.forbidden('Forbidden');
      case 404:
        return AppError.notFound('Resource not found');
      case 422:
        return AppError.validation(_extractErrorMessage(response));
      case 500:
        return AppError.server('Internal server error');
      case 503:
        return AppError.server('Service unavailable');
      default:
        return AppError.unknown('HTTP ${response.statusCode}');
    }
  }

  String _extractErrorMessage(Response response) {
    try {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data['message'] as String? ?? 'Request failed';
      }
      return 'Request failed';
    } catch (e) {
      return 'Request failed';
    }
  }
}
```

---

## Error Handling

### Enhanced AppError

```dart
// core/error/app_error.dart
sealed class AppError {
  final String message;
  final String? code;

  const AppError(this.message, {this.code});

  factory AppError.network(String msg) = NetworkError;
  factory AppError.server(String msg) = ServerError;
  factory AppError.validation(String msg) = ValidationError;
  factory AppError.unauthorized(String msg) = UnauthorizedError;
  factory AppError.forbidden(String msg) = ForbiddenError;
  factory AppError.notFound(String msg) = NotFoundError;
  factory AppError.timeout(String msg) = TimeoutError;
  factory AppError.unknown(String msg) = UnknownError;
}

class NetworkError extends AppError {
  const NetworkError(super.message, {super.code});
}

class ServerError extends AppError {
  const ServerError(super.message, {super.code});
}

class ValidationError extends AppError {
  final Map<String, String>? fieldErrors;

  const ValidationError(super.message, {super.code, this.fieldErrors});
}

class UnauthorizedError extends AppError {
  const UnauthorizedError(super.message, {super.code});
}

class ForbiddenError extends AppError {
  const ForbiddenError(super.message, {super.code});
}

class NotFoundError extends AppError {
  const NotFoundError(super.message, {super.code});
}

class TimeoutError extends AppError {
  const TimeoutError(super.message, {super.code});
}

class UnknownError extends AppError {
  const UnknownError(super.message, {super.code});
}
```

---

## Pagination

### Paginated Response DTO

```dart
// data/datasource/remote/dto/paginated_response_dto.dart
import 'package:json_annotation/json_annotation.dart';

part 'paginated_response_dto.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class PaginatedResponseDto<T> {
  final List<T> data;
  final int page;
  @JsonKey(name: 'page_size')
  final int pageSize;
  @JsonKey(name: 'total_items')
  final int totalItems;
  @JsonKey(name: 'total_pages')
  final int totalPages;

  PaginatedResponseDto({
    required this.data,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  factory PaginatedResponseDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PaginatedResponseDtoFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$PaginatedResponseDtoToJson(this, toJsonT);
}
```

### API Endpoint with Pagination

```dart
@GET('/users')
Future<PaginatedResponseDto<UserResponseDto>> getUsersPaginated(
  @Query('page') int page,
  @Query('limit') int limit,
);
```

### Repository with Pagination

```dart
@override
Future<Result<PaginatedList<User>, AppError>> getUsers({
  required int page,
  required int limit,
}) async {
  try {
    final response = await _remoteDataSource.getUsersPaginated(page, limit);

    final users = response.data.toDomain();
    final paginatedList = PaginatedList(
      items: users,
      page: response.page,
      pageSize: response.pageSize,
      totalItems: response.totalItems,
      totalPages: response.totalPages,
    );

    return Result.success(paginatedList);
  } on DioException catch (e) {
    return Result.failure(_handleDioError(e));
  }
}
```

---

## Caching Strategy

### Cache-First Pattern

```dart
// data/repository/user_repository_impl.dart
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remoteDataSource;
  final UserLocalDataSource _localDataSource;

  @override
  Future<Result<List<User>, AppError>> getUsers({
    bool forceRefresh = false,
  }) async {
    // Try cache first
    if (!forceRefresh) {
      try {
        final cached = await _localDataSource.getUsers();
        if (cached.isNotEmpty) {
          return Result.success(cached.map((e) => e.toDomain()).toList());
        }
      } catch (e) {
        // Cache failed, continue to network
      }
    }

    // Fetch from network
    try {
      final dtos = await _remoteDataSource.getUsers();
      final users = dtos.toDomain();

      // Update cache
      await _localDataSource.saveUsers(
        users.map((u) => u.toEntity()).toList(),
      );

      return Result.success(users);
    } on DioException catch (e) {
      // Network failed, try cache as fallback
      try {
        final cached = await _localDataSource.getUsers();
        if (cached.isNotEmpty) {
          return Result.success(cached.map((e) => e.toDomain()).toList());
        }
      } catch (_) {
        // Cache also failed
      }

      return Result.failure(_handleDioError(e));
    }
  }
}
```

---

## File Upload

### Multipart Request

```dart
@MultiPart()
@POST('/users/{id}/avatar')
Future<UserResponseDto> uploadAvatar(
  @Path('id') String id,
  @Part(name: 'avatar') File file,
);
```

### Usage

```dart
Future<Result<User, AppError>> uploadAvatar(String userId, File file) async {
  try {
    final dto = await _remoteDataSource.uploadAvatar(userId, file);
    return Result.success(dto.toDomain());
  } on DioException catch (e) {
    return Result.failure(_handleDioError(e));
  }
}
```

---

## Testing

### Mock API Client

```dart
// test/data/datasource/mock_user_api.dart
class MockUserApi extends Mock implements UserApi {}

void main() {
  late UserRemoteDataSourceImpl dataSource;
  late MockUserApi mockApi;

  setUp(() {
    mockApi = MockUserApi();
    dataSource = UserRemoteDataSourceImpl(mockApi);
  });

  group('UserRemoteDataSource', () {
    final testDto = UserResponseDto(
      id: '1',
      name: 'Test',
      email: 'test@example.com',
      createdAt: '2024-01-01T00:00:00Z',
    );

    test('getUsers returns list of DTOs', () async {
      // Arrange
      when(() => mockApi.getUsers())
          .thenAnswer((_) async => [testDto]);

      // Act
      final result = await dataSource.getUsers();

      // Assert
      expect(result, [testDto]);
      verify(() => mockApi.getUsers()).called(1);
    });

    test('getUserById returns single DTO', () async {
      // Arrange
      when(() => mockApi.getUserById('1'))
          .thenAnswer((_) async => testDto);

      // Act
      final result = await dataSource.getUserById('1');

      // Assert
      expect(result, testDto);
    });
  });
}
```

---

## DI Registration

```dart
// core/di/service_locator.dart
Future<void> setupDependencies() async {
  // Dio
  getIt.registerSingleton<DioClient>(DioClient());

  // API clients
  getIt.registerSingleton<UserApi>(
    UserApi(getIt<DioClient>().dio),
  );

  // Remote data sources
  getIt.registerSingleton<UserRemoteDataSource>(
    UserRemoteDataSourceImpl(getIt()),
  );

  // Repositories
  getIt.registerSingleton<UserRepository>(
    UserRepositoryImpl(getIt()),
  );

  await getIt.allReady();
}
```

---

## Checklist

**Setup:**
- ✅ Dio configured with base URL and timeouts
- ✅ Interceptors added (auth, logging)
- ✅ API endpoints centralized

**DTOs:**
- ✅ Response DTOs with @JsonSerializable
- ✅ Request DTOs for POST/PUT
- ✅ Code generation run

**API Client:**
- ✅ Retrofit API interface created
- ✅ HTTP methods annotated
- ✅ Path/Query/Body parameters defined

**Mappers:**
- ✅ DTO → Domain extension methods
- ✅ Domain → DTO for requests
- ✅ List mappers

**Error Handling:**
- ✅ DioException caught in repository
- ✅ HTTP status codes mapped to AppError
- ✅ Network errors handled

**Repository:**
- ✅ Implements domain interface
- ✅ Calls remote data source
- ✅ Maps DTOs to domain models
- ✅ Returns Result<T, AppError>

**DI:**
- ✅ Dio registered as Singleton
- ✅ API clients registered
- ✅ Data sources registered
- ✅ Repository registered

---

## Best Practices

**DO:**
- ✅ Use Retrofit for type-safe API calls
- ✅ Use DTOs for API layer
- ✅ Map DTOs to domain models in data layer
- ✅ Handle all HTTP error codes
- ✅ Add authentication interceptor
- ✅ Log requests in debug mode
- ✅ Implement token refresh
- ✅ Cache responses when appropriate
- ✅ Use pagination for lists

**DON'T:**
- ❌ Expose DTOs outside data layer
- ❌ Skip error handling
- ❌ Hardcode API URLs
- ❌ Store tokens insecurely
- ❌ Skip authentication
- ❌ Forget to handle timeouts
- ❌ Make synchronous network calls

---

## Related Documentation

- [Architecture Guide](../../docs/flutter_architecture.md) - Layer patterns
- [Result Skill](../result/Skill.md) - Error handling
- [CLAUDE.md](../../CLAUDE.md) - Essential rules

---

**Version:** 1.0.0
**Last Updated:** 2025-11-01
