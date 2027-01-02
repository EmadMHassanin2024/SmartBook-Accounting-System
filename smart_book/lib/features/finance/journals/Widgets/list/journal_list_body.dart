
import '../../../../../core/packages.dart';
import '../../../../inventory/widgets/inventory_list/inventory_search_bar.dart';
import 'package:smart_book/features/finance/journals/journal_exports.dart';

/// يعرض محتوى شاشة قائمة القيود مع البحث وحالات التحميل والخطأ والقائمة.
class JournalListBody extends StatelessWidget {
  final Future<void> Function({bool showLoading}) onRefresh;
  final void Function(JournalModel journal) onJournalTap;
  final void Function(int entryId) onDeleteJournal;

  const JournalListBody({
    super.key,
    required this.onRefresh,
    required this.onJournalTap,
    required this.onDeleteJournal,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        AppSearchBar(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          hintText: LanguageKeys.searchJournalHintKey,
          onChanged: (value) =>
              context.read<JournalListCubit>().searchJournals(value),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: BlocBuilder<JournalListCubit, JournalListState>(
            builder: (context, state) {
              if (state is JournalListLoading) {
                return const JournalLoadingStateWidget();
              }

              if (state is JournalListFailure) {
                return JournalErrorStateWidget(
                  error: state.error,
                  onRetry: () => onRefresh(showLoading: true),
                );
              }

              if (state is JournalListLoaded) {
                if (state.journals.isEmpty) {
                  return JournalEmptyStateWidget(
                    onRefresh: () => onRefresh(showLoading: false),
                  );
                }
                return JournalListItemsWidget(
                  journals: state.journals,
                  onRefresh: onRefresh,
                  onJournalTap: onJournalTap,
                  onDeleteJournal: onDeleteJournal,
                );
              }

              return const JournalLoadingStateWidget();
            },
          ),
        ),
      ],
    );
  }
}