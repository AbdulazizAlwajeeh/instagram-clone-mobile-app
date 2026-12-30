import 'package:yemengram/core/network/dio_client.dart';
import 'package:yemengram/core/storage/session_storage.dart';
import 'package:yemengram/core/storage/token_storage.dart';
import '../models/app_user_model.dart';
import 'auth_remote_data_source.dart';
import '../../../../core/error/exceptions.dart';

/// Concrete integration engine executing remote data transactions against the NestJS backend.
///
/// Leverages the provided [DioClient] to communicate with REST API endpoints,
/// administer active identity authentication loops, and manage user sessions.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  /// The global active HTTP client gateway leading directly into the NestJS API.
  final DioClient _dioClient;
  final SessionStorage sessionStorage;
  final TokenStorage tokenStorage;

  /// Creates a concrete remote data provider containing the operational [DioClient], [SessionStorage], and [TokenStorage] dependencies.
  const AuthRemoteDataSourceImpl(
    this._dioClient,
    this.sessionStorage,
    this.tokenStorage,
  );

  @override
  Future<AppUserModel> signUpWithEmailPassword({
    required String email,
    required String password,
    required String username,
  }) async {
    final response = await _dioClient.instance.post(
      '/auth/signup',
      data: {'username': username, 'email': email, 'password': password},
    );

    return AppUserModel.fromJson(response.data);
  }

  @override
  Future<AppUserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final response = await _dioClient.instance.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );

    await tokenStorage.saveToken(accessToken: response.data['access_token']);

    return AppUserModel.fromJson(response.data);
  }

  @override
  Future<void> signOut() async {
    await tokenStorage.clearTokens();
  }

  @override
  Future<AppUserModel?> getCurrentUser() async {
    try {
      // Evaluates immediate local cache checks using memory signatures.
      final sessionUser = sessionStorage.userId;
      if (sessionUser == null) {
        return null;
      } // Returns null smoothly if no user token session
      // footprint is recorded.

      return AppUserModel.fromJson({
        'id': sessionUser,
        'email': '',
        'username': '',
      });
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
