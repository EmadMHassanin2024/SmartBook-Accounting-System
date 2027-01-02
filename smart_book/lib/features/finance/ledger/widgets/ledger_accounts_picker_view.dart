import 'package:smart_book/features/finance/ledger/ledger_exports.dart';
import '../../../../core/packages.dart';
import 'ledger_account_tile.dart';


class LedgerAccountsPickerView extends StatelessWidget {
  const LedgerAccountsPickerView({super.key});

  static final NumberFormat _balanceFormat = NumberFormat('#,##0.00');

  Widget _buildRefreshableList({
    required Future<void> Function() onRefresh,
    required Widget child,
  }) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: child,
    );
  }

  Widget _buildErrorState(BuildContext context, LedgerState state, LedgerCubit cubit) {
    return _buildRefreshableList(
      onRefresh: cubit.fetchAccounts,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 120),
          const AppText(
            textKey: LanguageKeys.accountsLoadErrorKey,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 6),
          SmartText(
            state.accountsError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Center(
            child: ElevatedButton(
              onPressed: cubit.fetchAccounts,
              child: const AppText(textKey: LanguageKeys.retryKey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(LedgerCubit cubit) {
    return _buildRefreshableList(
      onRefresh: cubit.fetchAccounts,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(child: AppText(textKey: LanguageKeys.noAccountsFoundKey)),
          SizedBox(height: 12),
          Center(child: AppText(textKey: LanguageKeys.pullToRefreshAccountsKey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LedgerCubit>();

    return BlocBuilder<LedgerCubit, LedgerState>(
      buildWhen: (prev, curr) =>
      prev.loadingAccounts != curr.loadingAccounts ||
          prev.accountsError != curr.accountsError ||
          prev.accounts != curr.accounts ||
          prev.selectedAccountId != curr.selectedAccountId,
      builder: (context, state) {
        if (state.loadingAccounts) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.accountsError != null) {
          return _buildErrorState(context, state, cubit);
        }
        if (state.accounts.isEmpty) {
          return _buildEmptyState(cubit);
        }

        return _buildRefreshableList(
          onRefresh: cubit.fetchAccounts,
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.accounts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final account = state.accounts[index];
              return LedgerAccountTile(
                account: account,
                isSelected: account.accountId == state.selectedAccountId,
                balanceFormat: _balanceFormat,
                onTap: () => cubit.selectAccount(account.accountId),
              );
            },
          ),
        );
      },
    );
  }
}