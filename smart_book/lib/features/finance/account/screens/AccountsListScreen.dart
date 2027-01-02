import '../../../../core/packages.dart';
import '../../accounting/models/account_model.dart';
import '../../ledger/Screans/ledger_screen.dart';
import '../logic/AccountState.dart';
import '../logic/account_cubit.dart';

class AccountsListScreen extends StatefulWidget {
  final void Function(BuildContext context, AccountModel account)? onAccountTap;

  const AccountsListScreen({
    super.key,
    this.onAccountTap,
  });

  @override
  State<AccountsListScreen> createState() => _AccountsListScreenState();
}

class _AccountsListScreenState extends State<AccountsListScreen> {
  static final NumberFormat _balanceFormat = NumberFormat('#,##0.00');

  @override
  void initState() {
    super.initState();
    context.read<AccountCubit>().fetchAccounts();
  }

  void _openLedger(BuildContext context, AccountModel account) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LedgerScreen(accountId: account.accountId),
      ),
    );
  }

  void _showAccountActions(BuildContext context, AccountModel account) {
    if (widget.onAccountTap != null) {
      widget.onAccountTap!(context, account);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: SmartText(
                  account.accountName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: SmartText(account.accountType),
                trailing: SmartText(_balanceFormat.format(account.currentBalance)),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title:  AppText(textKey: LanguageKeys.ledgerKey),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openLedger(context, account);
                },
              ),
              ListTile(
                leading: Icon(Icons.info_outline),
                title: AppText(textKey: LanguageKeys.accountDetailsKey),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: SmartText(
                        '${account.accountName} (${account.accountType})',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppText(textKey: LanguageKeys.selectAccountKey)),
      body: BlocBuilder<AccountCubit, AccountState>(
        builder: (context, state) {
          switch (state) {
            case AccountInitial():
            case AccountLoading():
              return const Center(child: CircularProgressIndicator());
            case AccountError(:final message):
              return Center(child: SmartText(message));
            case AccountLoaded(:final accounts):
              if (accounts.isEmpty) {
                return const Center(child: AppText(textKey: LanguageKeys.noDataKey));
              }
              return ListView.separated(
                itemCount: accounts.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final account = accounts[index];
                  return ListTile(
                    title: SmartText(
                      account.accountName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: SmartText('${account.accountType}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SmartText(
                          _balanceFormat.format(account.currentBalance),
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.more_vert, size: 18),
                      ],
                    ),
                    onTap: () => _showAccountActions(context, account),
                  );
                },
              );
          }
        },
      ),
    );
  }
}