import 'package:smart_book/features/pos/auth_exports.dart';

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
      buildWhen: _shouldRebuild,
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
          final cartItems = state.cartItems;

          return Column(
            children: [
              // عنوان الفاتورة
              Container(
                padding: const EdgeInsets.all(16),
                child: const AppText(
                  textKey: LanguageKeys.newInvoice,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),

              // قائمة السلة
              Expanded(
                child: cartItems.isEmpty
                    ? const Center(
                  child: AppText(
                    textKey: LanguageKeys.emptyCart,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return POSCartItem(
                      key: ValueKey(item.product.id),
                      item: item,
                    );
                  },
                ),
              ),

              // ملخص السلة
              POSCartSummarySection(state: state),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

bool _shouldRebuild(PosState previous, PosState current) {
  if (previous.runtimeType != current.runtimeType) return true;

  if (previous is PosError && current is PosError) {
    return previous.message != current.message;
  }

  if (previous is PosLoaded && current is PosLoaded) {
    if (previous.cartItems.length != current.cartItems.length) return true;

    for (int i = 0; i < previous.cartItems.length; i++) {
      final oldItem = previous.cartItems[i];
      final newItem = current.cartItems[i];

      if (oldItem.quantity != newItem.quantity ||
          oldItem.product.id != newItem.product.id ||
          oldItem.product.price != newItem.product.price ||
          oldItem.product.name != newItem.product.name) {
        return true;
      }
    }
  }

  return false;
}