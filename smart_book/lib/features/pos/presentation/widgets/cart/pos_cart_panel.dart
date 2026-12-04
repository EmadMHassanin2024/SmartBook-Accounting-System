import 'package:smart_book/features/pos/auth_exports.dart';
import 'package:smart_book/features/pos/presentation/widgets/cart/pos_desktop_cart_header.dart';
import 'package:smart_book/features/pos/presentation/widgets/cart/pos_desktop_cart_items_list.dart';
import 'package:smart_book/features/pos/presentation/widgets/cart/pos_desktop_cart_panel_helpers.dart';

class POSDesktopCartPanel extends StatelessWidget {
  const POSDesktopCartPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PosCubit, PosState>(
      listenWhen: (previous, current) {
        if (current is! PosError) return false;
        if (previous is PosError) {
          return previous.message != current.message;
        }
        return true;
      },
      listener: (context, state) {
        if (!context.mounted || state is! PosError) return;
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: AppText.raw(
              state.message,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      buildWhen: shouldRebuildDesktopCartPanel,
      builder: (context, state) {
        if (state is PosInitial || state is PosLoadingProducts) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is PosError) {
          return Center(
            child: AppText.raw(
              state.message,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          );
        }

        if (state is PosLoaded) {
          return Column(
            children: [
              const POSDesktopCartHeader(),
              Expanded(
                child: POSDesktopCartItemsList(cartItems: state.cartItems),
              ),
              POSCartSummarySection(state: state),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}