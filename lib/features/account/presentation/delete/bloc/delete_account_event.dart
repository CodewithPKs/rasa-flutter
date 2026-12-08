part of 'delete_account_bloc.dart';

sealed class DeleteAccountEvent {
  const DeleteAccountEvent();
}

class DeleteAccountOpened extends DeleteAccountEvent {
  const DeleteAccountOpened();
}

class DeleteAccountConfirmed extends DeleteAccountEvent {
  const DeleteAccountConfirmed();
}
