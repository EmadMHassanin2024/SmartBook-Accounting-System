import 'package:smart_book/features/finance/ledger/ledger_exports.dart';

class LedgerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isPickerOpen;
  final ValueChanged<List<LedgerTransaction>> onExportPdf;

  const LedgerAppBar({
    super.key,
    required this.isPickerOpen,
    required this.onExportPdf,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LedgerCubit>();
    final currentAccount = cubit.currentAccount;

    return AppBar(
      title: isPickerOpen
          ? const AppText(textKey: LanguageKeys.selectAccountKey)
          : (currentAccount != null
          ? SmartText(currentAccount.accountName)
          : const AppText(textKey: LanguageKeys.ledgerTitleKey)),
      actions: [
        IconButton(
          icon: Icon(
            isPickerOpen
                ? Icons.receipt_long
                : Icons.account_balance_wallet_outlined,
          ),
          onPressed: cubit.toggleAccountsPicker,
        ),
        if (!isPickerOpen)
          BlocBuilder<LedgerCubit, LedgerState>(
            buildWhen: (previous, current) =>
            (previous is LedgerLoaded) != (current is LedgerLoaded),
            builder: (context, state) {
              return LedgerAppBarActions(
                onDateRangeSelected: cubit.updateDateRange,
                onExportPdf: () => onExportPdf(
                  state is LedgerLoaded ? state.transactions : const [],
                ),
                isExportEnabled: state is LedgerLoaded,
              );
            },
          ),
      ],
    );
  }
}