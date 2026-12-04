//يراقب كمية الصنف في السلة

import 'package:smart_book/features/pos/auth_exports.dart';

import 'ActiveQuantityStepper.dart';
import 'AddToCartButton.dart';

class CartQuantityControls extends StatelessWidget {
  final ProductModel product;

  const CartQuantityControls({
    super.key,
    required this.product,
  });

  int _resolveItemQuantity(PosState state) {
    // يحدث فقط عند حالة PosLoaded الخاصة بالمنتجات والسلة
    if (state is! PosLoaded) return 0;

    // TODO: دعم الوحدات المتعددة (بالمنتج والوحدة معاً)
    for (final item in state.cartItems) {
      if (item.product.id == product.id) {
        return item.quantity;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PosCubit, PosState, int>(
      selector: _resolveItemQuantity,
      builder: (context, quantity) {
        if (quantity > 0) {
          return ActiveQuantityStepper(
            product: product,
            quantity: quantity,
          );
        }

        return AddToCartButton(product: product);
      },
    );
  }
}