import 'package:equatable/equatable.dart';
import '../models/TrialBalanceItem.dart';

sealed class TrialBalanceState extends Equatable {
  const TrialBalanceState();

  @override
  List<Object?> get props => const [];
}

final class TrialBalanceInitial extends TrialBalanceState {
  const TrialBalanceInitial();
}

final class TrialBalanceLoading extends TrialBalanceState {
  const TrialBalanceLoading();
}

final class TrialBalanceError extends TrialBalanceState {
  final String message;

  const TrialBalanceError(this.message);

  @override
  List<Object?> get props => [message];
}

final class TrialBalanceLoaded extends TrialBalanceState {
  final List<TrialBalanceItem> items;
  final DateTime selectedDate;

  const TrialBalanceLoaded({
    required this.items,
    required this.selectedDate,
  });

  double get totalDebit =>
      items.fold(0.0, (sum, item) => sum + item.totalDebit);

  double get totalCredit =>
      items.fold(0.0, (sum, item) => sum + item.totalCredit);

  double get totalBalanceDebit =>
      items.fold(0.0, (sum, item) => sum + item.balanceDebit);

  double get totalBalanceCredit =>
      items.fold(0.0, (sum, item) => sum + item.balanceCredit);

  double get difference => (totalDebit - totalCredit).abs();

  @override
  List<Object?> get props => [
    items,
    selectedDate,
    totalDebit,
    totalCredit,
    totalBalanceDebit,
    totalBalanceCredit,
  ];
}