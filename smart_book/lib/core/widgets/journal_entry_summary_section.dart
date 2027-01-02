import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../features/auth/auth_exports.dart';

/// يعرض شريط الملخص وحالة الاعتماد عند تغيّر الحالة أو السطور.
class JournalEntrySummarySection extends StatelessWidget {
  final JournalEntryFormControllers controllers;

  const JournalEntrySummarySection({
    super.key,
    required this.controllers,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JournalEntryCubit, JournalEntryState>(
      buildWhen: (previous, current) {
        return previous.status != current.status ||
            previous.lines != current.lines;
      },
      builder: (context, state) {
        return JournalEntrySummaryBar(
          totalDebit: state.totalDebit,
          totalCredit: state.totalCredit,
          isBalanced: state.isBalanced,
          isSubmitting: state.status == JournalEntryStatus.submitting,
          onSubmit: () => JournalEntryActions.submitJournal(
            context,
            controllers: controllers,
          ),
        );
      },
    );
  }
}