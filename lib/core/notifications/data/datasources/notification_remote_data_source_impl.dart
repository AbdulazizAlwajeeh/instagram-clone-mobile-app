import 'package:yemengram/core/network/dio_client.dart';
import '../../../error/exceptions.dart';
import 'notification_remote_data_source.dart';

/// Concrete implementation of [NotificationRemoteDataSource] powered by the Supabase Client SDK.
///
/// Communicates directly with the remote Postgres cluster using asynchronous HTTP
/// connection pooling handled by Postgrest.
class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  /// The centralized, third-party backend database connection manager client instance.
  final DioClient _dioClient;

  /// Creates a [NotificationRemoteDataSourceImpl] instance with explicit client injection.
  const NotificationRemoteDataSourceImpl(this._dioClient);

  @override
  Future<void> upsertDeviceToken({
    required String token,
    required String platform,
  }) async {
    await _dioClient.instance.post(
      '/notifications/device-token',
      data: {'deviceToken': token, 'platform': platform},
    );
  }

  @override
  Future<void> deleteDeviceToken({required String token}) async {
    await _dioClient.instance.delete('notifications/device-token/$token');
  }
}
