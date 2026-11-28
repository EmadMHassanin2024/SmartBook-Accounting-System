import 'package:smart_book/features/pos/auth_exports.dart';

class POSQuantityControls extends StatelessWidget {
  final ProductModel product;
  final bool compact;

  const POSQuantityControls({
    super.key,
    required this.product,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonHeight = compact ? 32.0 : 36.0;

    return BlocSelector<PosCubit, PosState, int>(
      selector: (state) {
        if (state is! PosLoaded) return 0;
        for (final item in state.cartItems) {
          if (item.product.id == product.id) {
            return item.quantity;
          }
        }
        return 0;
      },
      builder: (context, quantity) {
        final cubit = context.read<PosCubit>();

        if (quantity > 0) {
          return SizedBox(
            height: buttonHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildBtn(
                  icon: Icons.remove,
                  onPressed: quantity > 1
                      ? () => cubit.decreaseCartItem(product)
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: AppText.raw(
                    '$quantity',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                _buildBtn(
                  icon: Icons.add,
                  onPressed: product.stock > quantity
                      ? () => cubit.addToCart(product)
                      : null,
                ),
              ],
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          height: buttonHeight,
          child: ElevatedButton(
            onPressed: product.stock > 0
                ? () => cubit.addToCart(product)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const AppText(
              textKey: LanguageKeys.add,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBtn({required IconData icon, required VoidCallback? onPressed}) {
    return IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      icon: Icon(icon, size: 16),
      onPressed: onPressed,
    );
  }
}