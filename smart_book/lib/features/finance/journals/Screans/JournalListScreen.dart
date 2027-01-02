import '../../../../core/packages.dart';
import '../../../../core/SnackbarHelper.dart';
import '../../../inventory/logic/InventoryCubit.dart';
import '../../../inventory/widgets/common/inventory_language_button.dart';
import 'package:smart_book/features/finance/journals/journal_exports.dart';

class JournalListScreen extends StatelessWidget {
  final String? businessModule;

  const JournalListScreen({
    super.key,
    this.businessModule,
  });

  @override
  Widget build(BuildContext context) {
    final String? initialActivity =
        context.read<InventoryCubit>().activityName ?? businessModule;

    return BlocProvider<JournalListCubit>(
      create: (_) => sl<JournalListCubit>()
        ..fetchJournals(
          showLoading: true,
          currentActivityName: initialActivity,
          businessModule: businessModule,
        ),
      child: Builder(
        builder: (screenContext) {
          final bool canPop = Navigator.canPop(screenContext);

          return BlocListener<JournalListCubit, JournalListState>(
            listenWhen: (_, current) => current is JournalListFailure,
            listener: (listenerContext, state) {
              if (!listenerContext.mounted) return;
              if (state is JournalListFailure) {
                SnackbarHelper.showError(state.error);
              }
            },
            child: Scaffold(
              backgroundColor: const Color(0xFFF5F5F5),
              appBar: AppBar(
                leading: canPop
                    ? const BackButton()
                    : const InventoryLanguageButton(),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AppText(
                      textKey: LanguageKeys.activity,
                      color: AppColors.primaryBlue,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Flexible(
                      child: SmartText(
                        ': ${initialActivity ?? ''}',
                        color: AppColors.primaryBlue,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                centerTitle: true,
              ),
              body: JournalListBody(
                onRefresh: ({bool showLoading = false}) =>
                    JournalListActions.refresh(
                      screenContext,
                      businessModule: businessModule,
                      showLoading: showLoading,
                    ),
                onJournalTap: (journal) => JournalListActions.openDetails(
                  screenContext,
                  journal,
                  businessModule: businessModule,
                ),
                onDeleteJournal: (entryId) =>
                    JournalListActions.deleteJournal(screenContext, entryId),
              ),
              floatingActionButton: FloatingActionButton.extended(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                onPressed: () => JournalListActions.openCreateEntry(
                  screenContext,
                  businessModule: businessModule,
                ),
                icon: const Icon(Icons.add, size: 22),
                label: const AppText(
                  textKey: LanguageKeys.addJournalEntryKey,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}