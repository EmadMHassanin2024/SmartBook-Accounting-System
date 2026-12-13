import 'package:flutter_bloc/flutter_bloc.dart';

import '../../journals/models/JournalDetailModel.dart';
import '../../journals/models/JournalModel.dart';
import '../../journals/repositories/JournalRepository.dart';
import 'journal_entry_state.dart';

class JournalEntryCubit extends Cubit<JournalEntryState> {
  final JournalRepository _journalRepository = JournalRepository();

  final List<JournalDetailModel> _lines = [];

  JournalEntryCubit() : super(JournalEntryInitial());

  List<JournalDetailModel> get lines => List.unmodifiable(_lines);

  double get totalDebit => _lines.fold<double>(
    0.0,
        (sum, item) => sum + item.debit,
  );

  double get totalCredit => _lines.fold<double>(
    0.0,
        (sum, item) => sum + item.credit,
  );

  bool get isBalanced =>
      _lines.isNotEmpty &&
          (totalDebit - totalCredit).abs() < 0.001 &&
          totalDebit > 0;

  void loadExistingLines(List<dynamic> details) {
    if (isClosed) return;

    try {
      final List<JournalDetailModel> parsedLines = [];

      for (final item in details) {
        if (item is Map<String, dynamic>) {
          parsedLines.add(JournalDetailModel.fromJson(item));
        } else if (item is Map) {
          parsedLines.add(
            JournalDetailModel.fromJson(Map<String, dynamic>.from(item)),
          );
        } else {
          throw const FormatException('عنصر تفاصيل القيد ليس بصيغة Map صحيحة');
        }
      }

      _lines
        ..clear()
        ..addAll(parsedLines);

      _triggerUpdate();
    } catch (e) {
      if (isClosed) return;
      emit(JournalEntryFailure('خطأ في تحميل تفاصيل القيد: $e'));
    }
  }

  void addLine(JournalDetailModel line) {
    if (isClosed) return;
    if (line.debit < 0 || line.credit < 0) {
      emit(
        JournalEntryFailure('لا يُسمح بقيم سالبة في المدين أو الدائن'),
      );
      return;
    }
    if (line.debit > 0 && line.credit > 0) {
      emit(
         JournalEntryFailure(
          'يجب إدخال قيمة في المدين أو الدائن فقط لكل سطر',
        ),
      );
      return;
    }
    if (line.debit == 0 && line.credit == 0) {
      emit( JournalEntryFailure('يرجى إدخال قيمة أكبر من الصفر'));
      return;
    }

    _lines.add(line);
    _triggerUpdate();
  }

  void removeLine(int index) {
    if (isClosed) return;
    if (index < 0 || index >= _lines.length) return;
    _lines.removeAt(index);
    _triggerUpdate();
  }

  Future<void> submitJournalEntry({
    required DateTime date,
    required String refNo,
    required String description,
    String? businessModule,
    int? entryId,
  }) async {
    if (isClosed) return;
    if (!isBalanced) {
      emit(JournalEntryFailure('القيد غير متوازن محاسبياً!'));
      return;
    }

    emit(JournalEntrySubmitting());

    try {
      final journal = JournalModel(
        entryId: entryId ?? 0,
        referenceNo: refNo.trim().isEmpty ? null : refNo.trim(),
        description:
        description.trim().isEmpty ? 'قيد يومية يدوي' : description.trim(),
        businessModule: businessModule,
        entryDate: date.toIso8601String(),
        totalDebit: totalDebit,
        totalCredit: totalCredit,
        details: List.unmodifiable(_lines),
      );

      final bool success = entryId != null
          ? await _journalRepository.updateJournal(entryId, journal)
          : await _journalRepository.saveJournal(journal);

      if (isClosed) return;

      if (success) {
        _lines.clear();
        emit(
          JournalEntrySuccess(
            entryId != null
                ? 'تم تحديث القيد بنجاح'
                : 'تم ترحيل القيد بنجاح',
          ),
        );
      } else {
        emit( JournalEntryFailure('فشل العملية على السيرفر'));
      }
    } catch (e) {
      if (isClosed) return;
      emit(
        JournalEntryFailure(e.toString().replaceAll('Exception:', '').trim()),
      );
    }
  }

  void _triggerUpdate() {
    if (isClosed) return;
    emit(
      JournalEntryLinesUpdated(
        lines: List.unmodifiable(_lines),
        totalDebit: totalDebit,
        totalCredit: totalCredit,
        isBalanced: isBalanced,
      ),
    );
  }
}