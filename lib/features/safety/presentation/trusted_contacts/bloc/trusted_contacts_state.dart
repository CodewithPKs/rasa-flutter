part of 'trusted_contacts_bloc.dart';

const kMaxTrustedContacts = 3;

enum TrustedContactsStatus { initial, loading, ready, failure }

/// One editable row. [id] keeps each row's fields steady while others change.
class ContactDraft extends Equatable {
  const ContactDraft({required this.id, this.name = '', this.phone = ''});
  final int id;
  final String name;
  final String phone;

  bool get complete =>
      name.trim().isNotEmpty &&
      phone.replaceAll(RegExp(r'\D'), '').length >= 10;

  @override
  List<Object?> get props => [id, name, phone];
}

class TrustedContactsState extends Equatable {
  const TrustedContactsState({
    this.status = TrustedContactsStatus.initial,
    this.rows = const [],
    this.saving = false,
    this.failure,
    this.saved,
    this.savedTick = 0,
  });

  final TrustedContactsStatus status;
  final List<ContactDraft> rows;
  final bool saving;
  final Failure? failure;

  /// One-shot: the list the server kept (numbers normalised).
  final List<TrustedContact>? saved;
  final int savedTick;

  bool get canAdd => rows.length < kMaxTrustedContacts;
  bool get canSave => !saving && rows.every((r) => r.complete);

  TrustedContactsState copyWith({
    TrustedContactsStatus? status,
    List<ContactDraft>? rows,
    bool? saving,
    Failure? Function()? failure,
    List<TrustedContact>? Function()? saved,
    int? savedTick,
  }) {
    return TrustedContactsState(
      status: status ?? this.status,
      rows: rows ?? this.rows,
      saving: saving ?? this.saving,
      failure: failure != null ? failure() : this.failure,
      saved: saved != null ? saved() : this.saved,
      savedTick: savedTick ?? this.savedTick,
    );
  }

  @override
  List<Object?> get props => [status, rows, saving, failure, saved, savedTick];
}
