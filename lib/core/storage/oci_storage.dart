import 'dart:io';
import 'package:dio/dio.dart';
import 'package:yemengram/core/network/dio_client.dart';

enum OciBucketType { avatars, posts }

class OciStorage {
  final DioClient _dioClient;

  // Plain Dio instance, since including the JWT auth header makes OCI return a bad request
  final Dio _rawDio = Dio();

  OciStorage(this._dioClient);

  Future<String> uploadFile({
    required File file,
    required OciBucketType bucketType,
  }) async {
    // ensures a dot inside a folder name doesn't accidentally get treated as the file extension
    final fileName = file.path.split('/').last;
    final extension = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : 'jpg';

    // Ask the backend for the PAR uploadUrl & publicUrl
    final parResponse = await _dioClient.instance.post(
      '/storage/upload-url',
      data: {'fileExtension': extension, 'type': bucketType.name},
    );

    final String uploadUrl = parResponse.data['uploadUrl'];
    final String publicUrl = parResponse.data['publicUrl'];

    // Upload the raw file bytes directly to OCI via PUT
    final fileLength = await file.length();
    await _rawDio.put(
      uploadUrl,
      data: file.openRead(),
      options: Options(
        headers: {
          Headers.contentLengthHeader: fileLength,
          Headers.contentTypeHeader: _getMimeType(extension),
        },
      ),
    );

    // Return the public URL to save in the database
    return publicUrl;
  }

  String _getMimeType(String ext) {
    switch (ext.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'mp4':
        return 'video/mp4';
      default:
        return 'image/jpeg';
    }
  }
}
