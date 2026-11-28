import 'package:smart_book/features/pos/auth_exports.dart';

class POSScreen extends StatelessWidget {
  const POSScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PosCubit, PosState>(

      listenWhen: (previous, current) =>
      previous != current && (current is PosError || current is PosSuccess),
      listener: (context, state) {
        if (!context.mounted) return;
        if (state is PosError) {
          SnackbarHelper.showError(state.message);
        } else if (state is PosSuccess) {
          SnackbarHelper.showSuccess(
            LanguageKeys.paymentSuccessMessage,
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          title: BlocBuilder<InventoryCubit, InventoryState>(
            builder: (context,currentState) {
              final String? activityName = context.read<InventoryCubit>() .activityName;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppText(
                    textKey: LanguageKeys.activity,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  AppText.raw(
                    ': $activityName',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              );
            },
          ),
        ),
        body: const POSResponsiveLayout(),
      ),
    );
  }
}