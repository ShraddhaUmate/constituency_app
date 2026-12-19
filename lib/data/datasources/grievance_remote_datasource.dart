import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/errors/sync_exception.dart';
import '../models/grievance_model.dart';

class GrievanceRemoteDataSource {
  final Dio _dio;

  GrievanceRemoteDataSource({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json'},
        ),
      );

  /// Uploads one grievance. Throws [SyncException] on any failure.
  Future<void> upload(GrievanceModel g) async {
    try {
      final response = await _dio.post(
        ApiConstants.grievancesPath,
        data: {
          'localId': g.id,
          'citizenName': g.citizenName,
          'mobile': g.mobile,
          'politicalClientId': g.clientId,
          'wardId': g.wardId,
          'category': g.category,
          'sentiment': g.sentiment,
          'notes': g.notes,
          'hasPhoto': g.photoPath != null,
          'createdAt': g.createdAt.toIso8601String(),
        },
        // A real server uses this key to ignore duplicate uploads
        options: Options(headers: {'Idempotency-Key': g.id}),
      );

      final code = response.statusCode ?? 0;
      if (code != 200 && code != 201) {
        throw SyncException('Server replied with status $code.');
      }
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  SyncException _mapError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const SyncException('The server took too long to respond.');
      case DioExceptionType.connectionError:
        return const SyncException(
          'No internet connection or the server cannot be reached.',
        );
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        if (code >= 500) {
          return SyncException('Server error ($code). Try again later.');
        }
        // 4xx: retrying the same data will not help
        return SyncException(
          'The server rejected this entry ($code).',
          retryable: false,
        );
      default:
        return const SyncException('Something went wrong while syncing.');
    }
  }
}