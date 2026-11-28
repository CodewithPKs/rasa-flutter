import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';

/// Turns the Rasa API's error envelope — `{ success:false, error:{ code,
/// message }, ... }` — into a typed [ServerException]. `message` may be a
/// string or a list of validation strings; both become one readable line.
ServerException serverExceptionFrom(ErrorResponse response) {
  final raw = response.rawData;
  String code = response.errorCode;
  String detail = response.errorMessage;

  if (raw is Map && raw['error'] is Map) {
    final error = raw['error'] as Map;
    final rawCode = error['code'];
    if (rawCode != null) code = rawCode.toString();
    final message = error['message'];
    if (message is List) {
      detail = message.map((e) => e.toString()).join(', ');
    } else if (message is String && message.isNotEmpty) {
      detail = message;
    }
  }

  final status = int.tryParse(response.errorCode) ?? 0;
  return ServerException(code: code, status: status, detail: detail);
}
