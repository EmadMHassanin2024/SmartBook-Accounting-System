

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/FinancialReportsRepository.dart';
import 'AccountState.dart';

class AccountCubit extends Cubit<AccountState> {
  final FinancialReportsRepository repository;

  AccountCubit(this.repository) : super(AccountInitial());

  Future<void> fetchAccounts() async {
    emit(AccountLoading());
    try {
      final accounts = await repository.getAccounts();
      if (isClosed) return;
      emit(AccountLoaded(accounts));
    } catch (e) {
      if (isClosed) return;
      emit(AccountError(e.toString()));
    }
  }
}