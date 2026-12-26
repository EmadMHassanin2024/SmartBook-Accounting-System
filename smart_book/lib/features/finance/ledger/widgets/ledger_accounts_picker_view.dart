import 'package:smart_book/features/finance/ledger/ledger_exports.dart';

class LedgerAccountsPickerView extends StatelessWidget {
  const LedgerAccountsPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LedgerCubit>();

    return BlocBuilder<LedgerCubit, LedgerState>(
      builder: (context, state) {
        if (state.loadingAccounts) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.accountsError != null) {
          return RefreshIndicator(
            onRefresh: cubit.fetchAccounts,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 120),
                Column(
                  children: [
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
                  ],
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

        if (state.accounts.isEmpty) {
          return RefreshIndicator(
            onRefresh: cubit.fetchAccounts,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 180),
                Center(
                  child: AppText(textKey: LanguageKeys.noAccountsFoundKey),
                ),
                SizedBox(height: 12),
                Center(
                  child: AppText(textKey: LanguageKeys.pullToRefreshAccountsKey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: cubit.fetchAccounts,
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.accounts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final account = state.accounts[index];
              final isSelected = account.accountId == state.selectedAccountId;

              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade200,
                  ),
                ),
                child: ListTile(
                  title: SmartText(
                    account.accountName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppText(textKey: LanguageKeys.accountCodeKey),
                      const SmartText(': '),
                      SmartText(account.accountCode),
                    ],
                  ),
                  trailing: SmartText(
                    account.currentBalance.toStringAsFixed(2),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: account.currentBalance >= 0
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  onTap: () => cubit.selectAccount(account.accountId),
                ),
              );
            },
          ),
        );
      },
    );
  }
}