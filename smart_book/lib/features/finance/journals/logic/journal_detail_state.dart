import 'package:equatable/equatable.dart';
import '../models/JournalDetailModel.dart';

class JournalDetailState extends Equatable {
  final List<JournalDetailModel> details;
  final double totalDebit;
  final double totalCredit;

  const JournalDetailState({
    this.details = const [],
    this.totalDebit = 0.0,
    this.totalCredit = 0.0,
  });

  bool get isBalanced =>
      details.isNotEmpty &&
          (totalDebit - totalCredit).abs() < 0.001 &&
          totalDebit > 0;

  JournalDetailState copyWith({
    List<JournalDetailModel>? details,
    double? totalDebit,
    double? totalCredit,
  }) {
    return JournalDetailState(
      details: details ?? this.details,
      totalDebit: totalDebit ?? this.totalDebit,
      totalCredit: totalCredit ?? this.totalCredit,
    );
  }

  @override
  List<Object?> get props => [details, totalDebit, totalCredit];
}