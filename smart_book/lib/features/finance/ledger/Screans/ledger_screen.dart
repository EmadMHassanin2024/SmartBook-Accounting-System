import 'package:smart_book/features/finance/ledger/ledger_exports.dart';

import '../widgets/ledger_accounts_picker_view.dart';
import '../widgets/ledger_app_bar.dart';
import '../widgets/ledger_body_view.dart';

class LedgerScreen extends StatelessWidget {
  final int accountId;

  const LedgerScreen({
    super.key,
    required this.accountId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LedgerCubit()..initialize(accountId: accountId),
      child: const _LedgerScreenView(),
    );
  }
}

class _LedgerScreenView extends StatelessWidget {
  const _LedgerScreenView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<LedgerCubit, LedgerState>(
      listenWhen: (previous, current) => current is LedgerError,
      listener: (context, state) {
        if (state is LedgerError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: SmartText(state.message),
                backgroundColor: Colors.red,
              ),
            );
        }
      },
      child: BlocSelector<LedgerCubit, LedgerState, bool>(
        selector: (state) => state.isAccountsPickerOpen,
        builder: (context, isPickerOpen) {
          return Scaffold(
            appBar: LedgerAppBar(
              isPickerOpen: isPickerOpen,
              onExportPdf: _exportToPdf,
            ),
            body: IndexedStack(
              index: isPickerOpen ? 0 : 1,
              children: const [
                LedgerAccountsPickerView(),
                LedgerBodyView(),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _exportToPdf(List<LedgerTransaction> transactions) async {}
}