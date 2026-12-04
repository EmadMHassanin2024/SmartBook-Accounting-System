
import 'package:smart_book/features/pos/auth_exports.dart';

import '../widgets/cart/pos_loaded_view.dart';
import '../widgets/cart/pos_loading_view.dart';
import '../widgets/cart/pos_submitting_view.dart';

class POSCartDetailsScreen extends StatelessWidget {
  const POSCartDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(textKey: LanguageKeys.pointOfSaleGeneral),
      ),
      body: BlocConsumer<PosCubit, PosState>(
        listenWhen: (previous, current) =>
        previous != current &&
            (current is PosSuccess || current is PosError),
        listener: (context, state) {
          if (!context.mounted) return;

          if (state is PosSuccess) {
            SnackbarHelper.showSuccess(
              LanguageKeys.paymentSuccessMessage,
            );
            if (context.mounted && Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          } else if (state is PosError) {
            SnackbarHelper.showError(state.message);
          }
        },
        buildWhen: (previous, current) {
          if (previous == current) return false;
          return current is PosInitial ||
              current is PosLoadingProducts ||
              current is PosSubmitting ||
              current is PosLoaded;
        },
        builder: (context, state) {
          if (state is PosInitial || state is PosLoadingProducts) {
            return const POSLoadingView();
          }

          if (state is PosSubmitting) {
            return const POSSubmittingView();
          }

          if (state is PosLoaded) {
            return POSLoadedView(state: state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}