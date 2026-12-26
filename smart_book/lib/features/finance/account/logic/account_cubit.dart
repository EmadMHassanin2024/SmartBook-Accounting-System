import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/FinancialReportsRepository.dart';
import 'AccountState.dart';

class AccountCubit extends Cubit<AccountState> {
  final FinancialReportsRepository repository;
  bool _isFetching = false;

  AccountCubit(this.repository) : super(AccountInitial());

  Future<void> fetchAccounts({bool forceRefresh = false}) async {
    if (isClosed || _isFetching) return;
    if (!forceRefresh && state is AccountLoaded) return;

    _isFetching = true;
    emit(AccountLoading());
    try {
      final accounts = await repository.getAccounts();
      if (isClosed) return;
      emit(AccountLoaded(accounts));
    } catch (e) {
      if (isClosed) return;
      emit(AccountError(e.toString().replaceAll('Exception:', '').trim()));
    } finally {
      _isFetching = false;
    }
  }
}