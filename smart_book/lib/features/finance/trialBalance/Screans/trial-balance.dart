import '../../../../core/packages.dart';
import '../../../../core/SnackbarHelper.dart';
import '../../../auth/widgets/auth_app_bar.dart';
import '../../repositories/FinancialReportsRepository.dart';
import 'package:smart_book/features/finance/trialBalance/export-Trail balance.dart';

class TrialBalanceScreen extends StatelessWidget {
  const TrialBalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrialBalanceCubit>(
      create: (_) => TrialBalanceCubit(
        sl<FinancialReportsRepository>(),
      )..fetchTrialBalance(DateTime.now()),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const AuthAppBar(
          primaryColor: AppColors.primaryBlue,
        ),
        body: Column(
          children: [
            const FilterBarWidget(),
            Expanded(
              child: BlocListener<TrialBalanceCubit, TrialBalanceState>(
                listenWhen: (_, current) => current is TrialBalanceError,
                listener: (context, state) {
                  if (state is TrialBalanceError) {
                    SnackbarHelper.showError(state.message);
                  }
                },
                child: BlocBuilder<TrialBalanceCubit, TrialBalanceState>(
                  builder: (context, state) {
                    return switch (state) {
                      TrialBalanceInitial() => const SizedBox.shrink(),
                      TrialBalanceLoading() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      TrialBalanceError(:final message) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SmartText(
                                message,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () =>
                                    context.read<TrialBalanceCubit>().retry(),
                                child: const AppText(
                                  textKey: LanguageKeys.retry,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      TrialBalanceLoaded(:final items) when items.isEmpty =>
                      const Center(
                        child: AppText(textKey: LanguageKeys.noDataKey),
                      ),
                      TrialBalanceLoaded(:final items) =>
                          TrialBalanceLoadedView(items: items),
                    };
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}