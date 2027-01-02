
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';

/// يجمع دوال الإجراءات والأحداث الخاصة بشاشة إدخال القيد المحاسبي.
class JournalEntryActions {
  const JournalEntryActions._();

  static Future<void> pickDate(BuildContext context) async {
    final cubit = context.read<JournalEntryCubit>();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && context.mounted) {
      cubit.changeDate(picked);
    }
  }

  static void addLine(
      BuildContext context, {
        required JournalEntryFormControllers controllers,
      }) {
    final cubit = context.read<JournalEntryCubit>();
    final state = cubit.state;
    final double debit = _parseAmount(controllers.debit.text);
    final double credit = _parseAmount(controllers.credit.text);
    final String lineDesc = controllers.lineDesc.text.trim();

    final JournalDetailModel detail = JournalDetailModel(
      accountId: state.selectedAccountId,
      accountName: state.selectedAccountName,
      debit: debit,
      credit: credit,
      description: lineDesc.isEmpty ? null : lineDesc,
    );

    cubit.addLine(detail);
    controllers.resetLineInputs();
  }

  static void submitJournal(
      BuildContext context, {
        required JournalEntryFormControllers controllers,
      }) {
    context.read<JournalEntryCubit>().submitJournalEntry(
      refNo: controllers.refNo.text,
      description: controllers.description.text,
    );
  }

  static String formatDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static double _parseAmount(String text) {
    final String clean = text.trim().replaceAll(',', '.');
    if (clean.isEmpty) return 0.0;
    return double.tryParse(clean) ?? 0.0;
  }
}