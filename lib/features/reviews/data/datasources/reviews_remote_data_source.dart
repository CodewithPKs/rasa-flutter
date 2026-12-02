import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/review_entities.dart';
import '../models/review_models.dart';

abstract interface class ReviewsRemoteDataSource {
  Future<ReviewPageModel> placeReviews(ReviewPlace place, String id, int page);
  Future<ReviewModel> submit(
    ReviewTarget target,
    String id,
    Map<String, dynamic> body,
  );
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  ReviewsRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  ServerException _toServerException(ErrorResponse r) => serverExceptionFrom(r);

  Map<String, dynamic> _map(Object? response) {
    if (response is SuccessResponse) {
      final d = response.data;
      return d is Map<String, dynamic> ? d : const {};
    }
    if (response is ErrorResponse) throw _toServerException(response);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Future<Object?> _call(Future<Object?> Function() run) async {
    try {
      return await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
  }

  @override
  Future<ReviewPageModel> placeReviews(
    ReviewPlace place,
    String id,
    int page,
  ) async => ReviewPageModel.fromJson(
    _map(
      await _call(
        () => _net.getAPICall(
          endpoint: switch (place) {
            ReviewPlace.spa => Endpoints.spaReviews,
            ReviewPlace.stay => Endpoints.stayReviews,
          },
          pathParameters: {'id': id},
          queryParameters: {'page': page, 'limit': 20},
        ),
      ),
    ),
  );

  @override
  Future<ReviewModel> submit(
    ReviewTarget target,
    String id,
    Map<String, dynamic> body,
  ) async => ReviewModel.fromJson(
    _map(
      await _call(
        () => _net.postAPICall(
          endpoint: switch (target) {
            ReviewTarget.spaVisit => Endpoints.reviewSpaVisit,
            ReviewTarget.stay => Endpoints.reviewStay,
            ReviewTarget.guest => Endpoints.reviewGuest,
          },
          pathParameters: {'id': id},
          data: body,
        ),
      ),
    ),
  );
}
