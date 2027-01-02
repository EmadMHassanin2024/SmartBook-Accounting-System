import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/FinancialReportsRepository.dart';
import '../models/TrialBalanceItem.dart';
import 'TrialBalanceState.dart';

class TrialBalanceCubit extends Cubit<TrialBalanceState> {
  final FinancialReportsRepository repository;
  DateTime _selectedDate = DateTime.now();

  DateTime get selectedDate => _selectedDate;

  TrialBalanceCubit(this.repository) : super(const TrialBalanceInitial());
  Future<void> changeDate(DateTime newDate) async {
    final isSameDay = _selectedDate.year == newDate.year &&
        _selectedDate.month == newDate.month &&
        _selectedDate.day == newDate.day;
    if (isSameDay) return;

    await fetchTrialBalance(newDate);
  }

  Future<void> fetchTrialBalance(DateTime date) async {
    if (isClosed) return;
    _selectedDate = date;
    emit(const TrialBalanceLoading());

    try {
      final data = await repository.getTrialBalance(date);
      if (isClosed) return;

      final mappedItems = data
          .map((e) => TrialBalanceItem.fromJson(e.toJson()))
          .toList();

      emit(TrialBalanceLoaded(items: mappedItems, selectedDate: date));
    } catch (e) {
      if (isClosed) return;
      emit(TrialBalanceError(e.toString()));
    }
  }

  Future<void> retry() => fetchTrialBalance(_selectedDate);
}