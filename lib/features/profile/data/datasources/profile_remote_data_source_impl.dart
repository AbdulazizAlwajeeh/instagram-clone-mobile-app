import 'dart:io';
import 'package:yemengram/core/network/dio_client.dart';
import 'package:yemengram/core/storage/oci_storage.dart';
import '../../../../core/posts/data/models/post_model.dart';
import '../models/user_profile_model.dart';
import 'profile_remote_data_source.dart';

/// Production implementation of [ProfileRemoteDataSource] powered by the NestJS backend API.
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient _dioClient;
  final OciStorage _ociStorage;

  /// Creates a [ProfileRemoteDataSourceImpl] with the required [DioClient] and [OciStorage] dependencies.
  const ProfileRemoteDataSourceImpl(this._dioClient, this._ociStorage);

  @override
  Future<UserProfileModel> getUserProfile(String userId) async {
    final response = await _dioClient.instance.get('/profiles/$userId');

    return UserProfileModel.fromJson(response.data);
  }

  @override
  Future<List<PostModel>> getUserPosts(String userId) async {
    final response = await _dioClient.instance.get(
      '/posts',
      queryParameters: {'profileId': userId},
    );

    return (response.data as List<dynamic>)
        .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> followUser(String targetUserId) async {
    await _dioClient.instance.post('/profiles/$targetUserId/follow');
  }

  @override
  Future<void> unfollowUser(String targetUserId) async {
    await _dioClient.instance.post('/profiles/$targetUserId/follow');
  }

  @override
  Future<void> editProfile({
    String? username,
    String? fullName,
    String? bio,
    dynamic imageFile,
  }) async {
    String? avatarUrl;

    // Upload to OCI 'avatars' bucket only if a new File was selected
    if (imageFile is File) {
      avatarUrl = await _ociStorage.uploadFile(
        file: imageFile,
        bucketType: OciBucketType.avatars,
      );
    }

    final payload = <String, dynamic>{
      'bio': ?bio,
      'avatarUrl': ?avatarUrl,
      'fullName': ?fullName,
      'username': ?username,
    };

    // Send the resulting publicUrl string (or omit if unchanged) to the profile endpoint
    if (payload.isNotEmpty) {
      await _dioClient.instance.patch('/profiles', data: payload);
    }
  }

  @override
  Future<bool> checkUsernameAvailability(String username) async {
    final response = await _dioClient.instance.get(
      '/profiles/check-username/$username',
    );

    return !response.data['isTaken'];
  }
}
