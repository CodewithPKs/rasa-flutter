import 'package:dio/dio.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/upload_ticket.dart';

abstract interface class ProfileMediaRemoteDataSource {
  Future<UploadTicket> createUploadUrl({
    required String purpose,
    required String contentType,
  });
  Future<void> putBytes(String uploadUrl, List<int> bytes, String contentType);
}

class ProfileMediaRemoteDataSourceImpl implements ProfileMediaRemoteDataSource {
  ProfileMediaRemoteDataSourceImpl({
    required Networking networking,
    Dio? uploader,
  }) : _net = networking,
       _uploader = uploader ?? Dio();
  final Networking _net;
  final Dio _uploader;

  @override
  Future<UploadTicket> createUploadUrl({
    required String purpose,
    required String contentType,
  }) async {
    final Object? res;
    try {
      res = await _net.postAPICall(
        endpoint: '/media/upload-url',
        data: {'purpose': purpose, 'contentType': contentType},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is SuccessResponse) {
      final d = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const {};
      return UploadTicket(
        uploadUrl: (d['uploadUrl'] ?? '').toString(),
        publicUrl: (d['publicUrl'] ?? '').toString(),
        contentType: contentType,
      );
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  @override
  Future<void> putBytes(
    String uploadUrl,
    List<int> bytes,
    String contentType,
  ) async {
    // Presigned R2 URL — goes straight to Cloudflare, NOT through our API.
    try {
      final resp = await _uploader.put<void>(
        uploadUrl,
        data: Stream.fromIterable([bytes]),
        options: Options(
          headers: {
            'Content-Type': contentType,
            Headers.contentLengthHeader: bytes.length,
          },
          contentType: contentType,
        ),
      );
      final code = resp.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw ServerException(
          code: 'upload_failed',
          status: code,
          detail: 'Upload failed ($code)',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        code: 'upload_failed',
        status: e.response?.statusCode ?? 0,
        detail: 'Could not upload the image',
      );
    }
  }
}
