import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/deletion_check.dart';

abstract interface class AccountRemoteDataSource {
  Future<DeletionCheck> checkDeletion();
  Future<void> deleteAccount();
}

class AccountRemoteDataSourceImpl implements AccountRemoteDataSource {
  AccountRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  Future<Map<String, dynamic>> _data(Future<Object?> Function() run) async {
    final Object? res;
    try {
      res = await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    if (res is SuccessResponse && res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  @override
  Future<DeletionCheck> checkDeletion() async {
    final d = await _data(
      () => _net.getAPICall(endpoint: Endpoints.accountDeletion),
    );
    final codes = {
      for (final b in (d['blockers'] as List<dynamic>? ?? const []))
        if (b is Map<String, dynamic>) '${b['code']}',
    };
    final losing = d['losing'];
    final lost = losing is Map<String, dynamic> ? losing : const {};
    return DeletionCheck(
      canDelete: d['canDelete'] == true,
      blockers: [
        for (final b in DeletionBlocker.values)
          if (codes.contains(b.code)) b,
      ],
      hasPlus: lost['plusUntil'] != null,
      upcomingTickets: (lost['upcomingTickets'] as num? ?? 0).toInt(),
    );
  }

  @override
  Future<void> deleteAccount() async {
    final d = await _data(
      () => _net.deleteAPICall(
        endpoint: Endpoints.account,
        data: const {'confirm': 'DELETE'},
      ),
    );
    if (d['deleted'] != true) {
      throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
    }
  }
}
