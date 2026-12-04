import 'package:smart_book/features/pos/auth_exports.dart';

bool shouldRebuildDesktopCartPanel(PosState previous, PosState current) {
  // التحديث الأولي أو التحميل أو الخطأ
  if (current is PosLoadingProducts || current is PosInitial) {
    return previous.runtimeType != current.runtimeType;
  }

  if (current is PosError) {
    return previous is! PosError || previous.message != current.message;
  }

  // التحديث الخاص بالسلة فقط داخل PosLoaded
  if (previous is PosLoaded && current is PosLoaded) {
    return !_areCartItemsEqual(previous.cartItems, current.cartItems);
  }

  // الدخول لأول مرة إلى PosLoaded
  if (current is PosLoaded) {
    return true;
  }

  return false;
}

bool _areCartItemsEqual(
    List<CartItemModel> oldList,
    List<CartItemModel> newList,
    ) {
  if (oldList.length != newList.length) return false;

  for (int i = 0; i < oldList.length; i++) {
    final oldItem = oldList[i];
    final newItem = newList[i];

    if (oldItem.quantity != newItem.quantity ||
        oldItem.product.id != newItem.product.id ||
        oldItem.product.price != newItem.product.price ||
        oldItem.product.name != newItem.product.name) {
      return false;
    }
  }

  return true;
}