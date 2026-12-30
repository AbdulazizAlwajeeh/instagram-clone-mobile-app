import 'package:yemengram/core/network/dio_client.dart';
import '../../../../core/posts/data/models/post_model.dart';
import 'feed_remote_data_source.dart';

/// Concrete implementation of [FeedRemoteDataSource] leveraging the NestJS backend API.
class FeedRemoteDataSourceImpl implements FeedRemoteDataSource {
  final DioClient _dioClient;

  /// Creates a [FeedRemoteDataSourceImpl] instance initialized with [DioClient].
  FeedRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<PostModel>> getFollowedUsersPostsRaw({
    required String userId,
    required int limit,
    required DateTime? lastPostTimestamp,
  }) async {
    final response = await _dioClient.instance.get('/posts/feed');

    return (response.data as List<dynamic>)
        .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
