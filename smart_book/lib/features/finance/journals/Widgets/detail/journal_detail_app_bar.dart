import '../../../../../core/localization/language_keys.dart';
import '../../../../../core/packages.dart';
import '../../../../../core/widgets/app_text.dart';
import '../../../../../core/widgets/smart_text.dart';
import '../../../Account/logic/AccountState.dart';
import '../../../Account/logic/account_cubit.dart';
import '../../../accounting/models/account_model.dart';
import '../../../ledger/Screans/ledger_screen.dart';

class AccountsListScreen extends StatelessWidget {
  final bool selectionMode;
  final ValueChanged<AccountModel>? onAccountSelected;

  const AccountsListScreen({
    super.key,
    this.selectionMode = false,
    this.onAccountSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(textKey: LanguageKeys.selectAccountKey),
      ),
      body: BlocBuilder<AccountCubit, AccountState>(
        builder: (context, state) {
          if (state is AccountLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AccountLoaded) {
            if (state.accounts.isEmpty) {
              return const Center(
                child: AppText(textKey: LanguageKeys.noAccountsKey),
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AccountCubit>().fetchAccounts(),
              child: ListView.separated(
                itemCount: state.accounts.length,
                separatorBuilder: (ctx, i) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final account = state.accounts[index];
                  return ListTile(
                    title: SmartText(
                      account.accountName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: SmartText('النوع: ${account.accountType}'),
                    trailing: SmartText(
                      account.currentBalance.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      if (selectionMode) {
                        onAccountSelected?.call(account);
                        Navigator.pop(context, account);
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              LedgerScreen(accountId: account.accountId),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          } else if (state is AccountError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SmartText(
                      'خطأ: ${state.message}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<AccountCubit>().fetchAccounts(),
                      icon: const Icon(Icons.refresh),
                      label: const AppText(textKey: LanguageKeys.retry),
                    ),
                  ],
                ),
              ),
            );
          }
          return const Center(
            child: AppText(textKey: LanguageKeys.noAccountsKey),
          );
        },
      ),
    );
  }
}