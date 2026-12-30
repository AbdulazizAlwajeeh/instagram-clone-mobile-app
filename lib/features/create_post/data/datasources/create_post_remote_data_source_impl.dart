import 'dart:io';
import 'package:yemengram/core/network/dio_client.dart';
import 'package:yemengram/core/storage/oci_storage.dart';
import 'create_post_remote_data_source.dart';

/// Implementation of [CreatePostRemoteDataSource] utilizing the NestJS backend API and OCI Storage.
///
/// This class handles uploading binary media to OCI Object Storage and storing
/// the post records via the NestJS REST API.
class CreatePostRemoteDataSourceImpl implements CreatePostRemoteDataSource {
  final DioClient _dioClient;
  final OciStorage _ociStorage;

  /// Creates a new instance of [CreatePostRemoteDataSourceImpl] with a [DioClient] and [OciStorage].
  const CreatePostRemoteDataSourceImpl(this._dioClient, this._ociStorage);

  @override
  Future<void> createPost({
    required String caption,
    required File mediaFile,
    required String authorId,
  }) async {
    // Upload the media file to the OCI 'posts' bucket and get its public URL
    final String mediaUrl = await _ociStorage.uploadFile(
      file: mediaFile,
      bucketType: OciBucketType.posts,
    );

    // Create the post record in the backend with the returned URL
    await _dioClient.instance.post(
      '/posts',
      data: {'caption': caption, 'mediaUrl': mediaUrl},
    );
  }
}
