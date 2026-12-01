part of 'id_verify_bloc.dart';

sealed class IdVerifyEvent {
  const IdVerifyEvent();
}

class IdVerifyOpened extends IdVerifyEvent {
  const IdVerifyOpened();
}

class IdDocTypePicked extends IdVerifyEvent {
  const IdDocTypePicked(this.type);
  final IdDocType type;
}

class IdLast4Changed extends IdVerifyEvent {
  const IdLast4Changed(this.value);
  final String value;
}

class IdPhotoPicked extends IdVerifyEvent {
  const IdPhotoPicked(this.path);
  final String path;
}

class IdSubmitted extends IdVerifyEvent {
  const IdSubmitted();
}
