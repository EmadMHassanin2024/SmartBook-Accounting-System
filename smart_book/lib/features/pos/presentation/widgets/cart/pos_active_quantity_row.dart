//صف العداد: [ - ]   [ + ].
import 'package:smart_book/features/pos/auth_exports.dart';

class POSActiveQuantityRow extends StatelessWidget {
  final ProductModel product;
  final bool compact;

  const POSActiveQuantityRow({
    super.key,
    required this.product,
    required this.compact,
  });

  int _selectProductQuantity(PosState state) {
    if (state is! PosLoaded) return 0;
    for (final item in state.cartItems) {
      if (item.product.id == product.id) {
        return item.quantity;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PosCubit>();
    final buttonHeight = compact ? 32.0 : 36.0;

    return BlocSelector<PosCubit, PosState, int>(
      selector: _selectProductQuantity,
      builder: (context, quantity) {
        return SizedBox(
          height: buttonHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _QuantityIconButton(
                icon: Icons.remove,
                onPressed: () => cubit.decreaseCartItem(product),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SmartText(
                  '$quantity',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _QuantityIconButton(
                icon: Icons.add,
                onPressed: product.stock > quantity
                    ? () => cubit.addToCart(product)
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuantityIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _QuantityIconButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      icon: Icon(icon, size: 16),
      onPressed: onPressed,
    );
  }
}