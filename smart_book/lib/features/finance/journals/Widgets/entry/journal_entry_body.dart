import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';
import '../../../../../core/widgets/journal_entry_lines_section.dart';
import '../../../../../core/widgets/journal_entry_summary_section.dart';


/// يعرض محتوى شاشة إدخال القيد المحاسبي من بيانات الرأس والسطور والملخص السفلي.
class JournalEntryBody extends StatelessWidget {
  final JournalEntryFormControllers controllers;

  const JournalEntryBody({
    super.key,
    required this.controllers,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime selectedDate = context.select<JournalEntryCubit, DateTime>(
          (cubit) => cubit.state.selectedDate,
    );

    final int selectedAccountId = context.select<JournalEntryCubit, int>(
          (cubit) => cubit.state.selectedAccountId,
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                JournalEntryHeaderCard(
                  selectedDate: selectedDate,
                  refNoController: controllers.refNo,
                  descriptionController: controllers.description,
                  onPickDate: () => JournalEntryActions.pickDate(context),
                  formatDate: JournalEntryActions.formatDate,
                ),
                const SizedBox(height: 12),
                JournalEntryLineComposerCard(
                  selectedAccountId: selectedAccountId,
                  onAccountChanged: (value) {
                    if (value == null) return;
                    context.read<JournalEntryCubit>().selectAccount(
                      id: value,
                      name: 'حساب الصندوق الرئيسي',
                    );
                  },
                  debitController: controllers.debit,
                  creditController: controllers.credit,
                  lineDescController: controllers.lineDesc,
                  onAddLine: () => JournalEntryActions.addLine(
                    context,
                    controllers: controllers,
                  ),
                ),
                const SizedBox(height: 12),
                const JournalEntryLinesSection(),
              ],
            ),
          ),
        ),
        JournalEntrySummarySection(
          controllers: controllers,
        ),
      ],
    );
  }
}