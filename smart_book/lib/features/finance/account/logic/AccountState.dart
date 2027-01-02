
import 'package:smart_book/features/finance/accounting/models/account_model.dart';



sealed class AccountState {}

class AccountInitial extends AccountState {}

class AccountLoading extends AccountState {}

class AccountLoaded extends AccountState {
  final List<AccountModel> accounts;

  AccountLoaded(this.accounts);
}

class AccountError extends AccountState {
  final String message;

  AccountError(this.message);
}