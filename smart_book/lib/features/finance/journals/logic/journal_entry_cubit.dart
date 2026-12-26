import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/JournalDetailModel.dart';
import '../models/JournalModel.dart';
import '../repositories/JournalRepository.dart';
import 'journal_entry_state.dart';

class JournalEntryCubit extends Cubit<JournalEntryState> {
  final JournalRepository _journalRepository;
  final String? businessModule;

  JournalEntryCubit(
      this._journalRepository, {
        this.businessModule,
      }) : super(JournalEntryState());

  void changeDate(DateTime date) {
    emit(state.copyWith(
      selectedDate: date,
      status: JournalEntryStatus.initial,
      clearFeedback: true,
    ));
  }

  void selectAccount({required int id, required String name}) {
    emit(state.copyWith(
      selectedAccountId: id,
      selectedAccountName: name,
      status: JournalEntryStatus.initial,
      clearFeedback: true,
    ));
  }

  void addLine(JournalDetailModel line) {
    if (line.debit < 0 || line.credit < 0) {
      _emitError("لا يُسمح بقيم سالبة في المدين أو الدائن");
      return;
    }
    if (line.debit > 0 && line.credit > 0) {
      _emitError("يجب إدخال قيمة في المدين أو الدائن فقط لكل سطر");
      return;
    }
    if (line.debit == 0 && line.credit == 0) {
      _emitError("يرجى إدخال قيمة أكبر من الصفر");
      return;
    }

    final updatedLines = List<JournalDetailModel>.from(state.lines)..add(line);
    emit(state.copyWith(
      lines: updatedLines,
      status: JournalEntryStatus.initial,
      clearFeedback: true,
    ));
  }

  void removeLine(int index) {
    if (index < 0 || index >= state.lines.length) return;
    final updatedLines = List<JournalDetailModel>.from(state.lines)..removeAt(index);
    emit(state.copyWith(
      lines: updatedLines,
      status: JournalEntryStatus.initial,
      clearFeedback: true,
    ));
  }

  Future<void> submitJournalEntry({
    required String refNo,
    required String description,
  }) async {
    if (!state.isBalanced) {
      _emitError("القيد غير متوازن؛ يجب تساوي إجمالي المدين والدائن");
      return;
    }

    emit(state.copyWith(status: JournalEntryStatus.submitting, clearFeedback: true));

    try {
      final journal = JournalModel(
        entryId: 0,
        referenceNo: refNo.trim().isEmpty ? null : refNo.trim(),
        description: description.trim(),
        entryDate: state.selectedDate.toIso8601String(),
        businessModule: businessModule,
        totalDebit: state.totalDebit,
        totalCredit: state.totalCredit,
        details: state.lines,
      );

      final success = await _journalRepository.saveJournal(journal);
      if (isClosed) return;

      if (success) {
        // إعادة ضبط الحالة بالكامل مع رسالة النجاح
        emit(JournalEntryState(
          status: JournalEntryStatus.success,
          feedbackMessage: "تم حفظ القيد بنجاح",
        ));
      } else {
        _emitError("فشل الحفظ على السيرفر");
      }
    } catch (e) {
      if (isClosed) return;
      _emitError(e.toString());
    }
  }

  void _emitError(String message) {
    emit(state.copyWith(
      status: JournalEntryStatus.failure,
      feedbackMessage: message,
    ));
  }
}