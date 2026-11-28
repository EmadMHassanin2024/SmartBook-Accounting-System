// مسؤول عن حالة كمية المنتج في السلة وأزرار الإضافة والنقصان


import 'package:smart_book/features/pos/auth_exports.dart';

class CartQuantityControls extends StatelessWidget {
  final ProductModel product;

  const CartQuantityControls({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PosCubit, PosState, int>(
      selector: (state) {
        if (state is! PosLoaded) return 0;

        // TODO: ( الوحدات المتعددة، (بالمنتج والوحدة معاً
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
            height: 34,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.remove, size: 20),
                  onPressed: quantity > 1 ? () => cubit.decreaseCartItem(product) : null,
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                  child: AppText.raw(
                    '$quantity',
                    key: ValueKey(quantity),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.add, size: 20),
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
          height: 34,
          child: ElevatedButton(
            onPressed: product.stock > 0
                ? () => cubit.addToCart(product)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              padding: EdgeInsets.zero,
            ),
            child: const AppText(
              textKey: LanguageKeys.add,
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      },
    );
  }
}