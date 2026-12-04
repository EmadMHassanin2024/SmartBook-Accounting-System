import 'package:smart_book/features/pos/auth_exports.dart';
import 'package:smart_book/features/pos/presentation/widgets/cart/pos_active_quantity_row.dart';
import 'package:smart_book/features/pos/presentation/widgets/cart/pos_add_item_button.dart';

class POSQuantityControls extends StatelessWidget {
  final ProductModel product;
  final bool compact;

  const POSQuantityControls({
    super.key,
    required this.product,
    this.compact = false,
  });

  bool _hasProductInCart(PosState state) {
    if (state is! PosLoaded) return false;
    for (final item in state.cartItems) {
      if (item.product.id == product.id && item.quantity > 0) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PosCubit, PosState, bool>(
      selector: _hasProductInCart,
      builder: (context, hasItem) {
        if (hasItem) {
          return POSActiveQuantityRow(
            product: product,
            compact: compact,
          );
        }

        return POSAddItemButton(
          product: product,
          compact: compact,
        );
      },
    );
  }
}