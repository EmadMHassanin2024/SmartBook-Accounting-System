import 'package:equatable/equatable.dart';
import '../models/JournalDetailModel.dart';

enum JournalEntryStatus { initial, submitting, success, failure }

class JournalEntryState extends Equatable {
  final DateTime selectedDate;
  final int selectedAccountId;
  final String selectedAccountName;
  final List<JournalDetailModel> lines;
  final JournalEntryStatus status;
  final String? feedbackMessage; // يحمل رسالة النجاح أو الخطأ

  JournalEntryState({
    DateTime? selectedDate,
    this.selectedAccountId = 1,
    this.selectedAccountName = 'حساب الصندوق الرئيسي',
    this.lines = const [],
    this.status = JournalEntryStatus.initial,
    this.feedbackMessage,
  }) : selectedDate = selectedDate ?? DateTime.now();

  // دوال مساعدة (Getters) محسوبة تلقائياً
  double get totalDebit => lines.fold(0.0, (sum, item) => sum + item.debit);
  double get totalCredit => lines.fold(0.0, (sum, item) => sum + item.credit);
  bool get isBalanced =>
      lines.isNotEmpty &&
          (totalDebit - totalCredit).abs() < 0.001 &&
          totalDebit > 0;

  JournalEntryState copyWith({
    DateTime? selectedDate,
    int? selectedAccountId,
    String? selectedAccountName,
    List<JournalDetailModel>? lines,
    JournalEntryStatus? status,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return JournalEntryState(
      selectedDate: selectedDate ?? this.selectedDate,
      selectedAccountId: selectedAccountId ?? this.selectedAccountId,
      selectedAccountName: selectedAccountName ?? this.selectedAccountName,
      lines: lines ?? this.lines,
      status: status ?? this.status,
      feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
    selectedDate,
    selectedAccountId,
    selectedAccountName,
    lines,
    status,
    feedbackMessage,
  ];
}