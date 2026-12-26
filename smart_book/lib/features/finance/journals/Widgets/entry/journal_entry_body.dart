import 'package:smart_book/features/finance/journals/journal_exports.dart';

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

    final int? selectedAccountId = context.select<JournalEntryCubit, int?>(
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
                  onAccountChanged: (id) {
                    if (id == null) return;
                    final accountState = context.read<AccountCubit>().state;
                    String accountName = '';
                    if (accountState is AccountLoaded) {
                      for (final account in accountState.accounts) {
                        if (account.accountId == id) {
                          accountName = account.accountName;
                          break;
                        }
                      }
                    }
                    context.read<JournalEntryCubit>().selectAccount(
                      id: id,
                      name: accountName,
                    );
                  },
                  onOpenAccountsList: () async {
                    final AccountCubit accountCubit =
                    context.read<AccountCubit>();
                    final selected = await Navigator.push<AccountModel>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider<AccountCubit>.value(
                          value: accountCubit,
                          child: const AccountsListScreen(selectionMode: true),
                        ),
                      ),
                    );
                    if (selected != null && context.mounted) {
                      context.read<JournalEntryCubit>().selectAccount(
                        id: selected.accountId,
                        name: selected.accountName,
                      );
                    }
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