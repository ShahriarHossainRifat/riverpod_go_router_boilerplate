import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_go_router_boilerplate/core/network/api_client.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/domain/repositories/auth_repository.dart';

/// Mock for [FlutterSecureStorage].
class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage;

/// Mock for [ApiClient].
class MockApiClient extends Mock implements ApiClient;

/// Mock for [AuthRepository].
class MockAuthRepository extends Mock implements AuthRepository;
