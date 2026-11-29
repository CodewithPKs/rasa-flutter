import 'package:equatable/equatable.dart';

/// A presigned R2 upload slot returned by the backend.
class UploadTicket extends Equatable {
  const UploadTicket({
    required this.uploadUrl,
    required this.publicUrl,
    required this.contentType,
  });
  final String uploadUrl;
  final String publicUrl;
  final String contentType;
  @override
  List<Object?> get props => [uploadUrl, publicUrl];
}
