import 'package:yemengram/core/network/dio_client.dart';
import '../models/comment_model.dart';
import '../models/post_model.dart';
import 'post_detail_remote_data_source.dart';

/// Concrete implementation of [PostDetailRemoteDataSource] using [DioClient].
///
/// Handles REST API requests, endpoints, and conversion
/// of JSON responses into clean Dart domain models.
class PostDetailRemoteDataSourceImpl implements PostDetailRemoteDataSource {
  /// Direct client reference to communicate with your NestJS backend application instance.
  final DioClient _dioClient;

  /// Creates a [PostDetailRemoteDataSourceImpl] instance with the required client injection.
  const PostDetailRemoteDataSourceImpl(this._dioClient);

  @override
  Future<PostModel> getPostById(String postId) async {
    final respone = await _dioClient.instance.get('/posts/$postId');
    return PostModel.fromJson(respone.data);
  }

  @override
  Future<void> toggleLikePost(String postId) async {
    await _dioClient.instance.post('/posts/$postId/like');
  }

  @override
  Future<List<CommentModel>> getPostComments(String postId) async {
    final response = await _dioClient.instance.get('/posts/$postId/comments');
    return (response.data as List<dynamic>)
        .map((json) => CommentModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addComment({
    required String postId,
    required String text,
  }) async {
    await _dioClient.instance.post(
      '/posts/$postId/comments',
      data: {'message': text},
    );
  }

  @override
  Future<void> reportPost({required String postId}) async {
    await _dioClient.instance.post('/posts/$postId/report');
  }
}
