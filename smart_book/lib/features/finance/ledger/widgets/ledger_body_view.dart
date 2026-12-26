import 'package:smart_book/features/finance/ledger/ledger_exports.dart';

class LedgerBodyView extends StatelessWidget {
  const LedgerBodyView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LedgerCubit>();

    return RefreshIndicator(
      onRefresh: cubit.fetchLedgerForSelectedAccount,
      child: BlocBuilder<LedgerCubit, LedgerState>(
        builder: (context, state) {
          if (state is LedgerLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LedgerLoaded) {
            if (state.transactions.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Center(
                    child: AppText(textKey: LanguageKeys.noDataFoundKey),
                  ),
                ],
              );
            }

            return Column(
              children: [
                LedgerSummaryHeader(state: state),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: state.transactions.length,
                    itemBuilder: (context, index) => LedgerItemCard(
                      transaction: state.transactions[index],
                    ),
                  ),
                ),
              ],
            );
          }

          if (state is LedgerError) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 120),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      SmartText(state.message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: cubit.fetchLedgerForSelectedAccount,
                        child: const AppText(textKey: LanguageKeys.retryKey),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 150),
              Center(
                child:
                AppText(textKey: LanguageKeys.selectAccountToViewLedgerKey),
              ),
            ],
          );
        },
      ),
    );
  }
}