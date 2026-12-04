import 'package:smart_book/features/pos/auth_exports.dart';

bool shouldRebuildFloatingCartBar(PosState previous, PosState current) {
  if (previous is PosLoaded && current is PosLoaded) {
    return previous.cartItems != current.cartItems ||
        previous.totalAmount != current.totalAmount;
  }

  return current is PosLoaded || previous is PosLoaded;
}

int calculateTotalCartQuantity(List<CartItemModel> cartItems) {
  return cartItems.fold<int>(0, (sum, item) => sum + item.quantity);
}