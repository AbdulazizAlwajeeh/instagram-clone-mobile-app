import 'package:yemengram/core/network/dio_client.dart';
import '../../../../core/posts/data/models/post_model.dart';
import '../../../../core/posts/domain/entities/post.dart';
import 'explore_remote_data_source.dart';

/// Implementation of [ExploreRemoteDataSource] interacting with NestJS backend API.
class ExploreRemoteDataSourceImpl implements ExploreRemoteDataSource {
  final DioClient _dioClient;

  /// Creates an instance of [ExploreRemoteDataSourceImpl] with a [DioClient].
  const ExploreRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<Post>> getAllPosts() async {
    final response = await _dioClient.instance.get('/posts');

    return (response.data as List<dynamic>)
        .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
