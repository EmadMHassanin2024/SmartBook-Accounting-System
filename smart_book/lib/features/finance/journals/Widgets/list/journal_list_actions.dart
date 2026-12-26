import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../Screans/JournalDetailScreen.dart';
import '../../Screans/journal_entry_screen.dart';
import '../../repositories/JournalRepository.dart';

class JournalListActions {
  static Future<void> refresh(
      BuildContext context, {
        String? businessModule,
        bool showLoading = false,
      }) async {
    final cubit = context.read<JournalListCubit>();
    await cubit.fetchJournals(
      showLoading: showLoading,
      currentActivityName: cubit.activityName,
      businessModule: businessModule,
      clearModuleFilter: businessModule == null,
    );
  }

  static Future<void> openDetails(
      BuildContext context,
      JournalModel journal, {
        String? businessModule,
      }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JournalDetailScreen(journal: journal),
      ),
    );

    if (!context.mounted) return;
    await refresh(
      context,
      businessModule: businessModule,
      showLoading: false,
    );
  }

  static Future<void> openCreateEntry(
      BuildContext context, {
        String? businessModule,
        int? entryId,
      }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider<JournalEntryCubit>(
          create: (_) => JournalEntryCubit(
            sl<JournalRepository>(),
            businessModule: businessModule,
          ),
          child: JournalEntryScreen(
            businessModule: businessModule,
            entryId: entryId,
          ),
        ),
      ),
    );

    if (!context.mounted) return;
    await refresh(
      context,
      businessModule: businessModule,
      showLoading: false,
    );
  }

  static Future<void> deleteJournal(
      BuildContext context,
      int entryId,
      ) async {
    final bool confirmed = await showDeleteJournalDialog(context);
    if (!confirmed || !context.mounted) return;
    await context.read<JournalListCubit>().deleteJournal(entryId);
  }
}