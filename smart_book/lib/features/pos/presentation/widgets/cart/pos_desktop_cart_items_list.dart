import 'package:smart_book/features/pos/auth_exports.dart';

class POSDesktopCartItemsList extends StatelessWidget {
  final List<CartItemModel> cartItems;

  const POSDesktopCartItemsList({
    super.key,
    required this.cartItems,
  });

  @override
  Widget build(BuildContext context) {
    if (cartItems.isEmpty) {
      return const Center(
        child: AppText(
          textKey: LanguageKeys.emptyCart,
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: cartItems.length,
      itemBuilder: (context, index) {
        final item = cartItems[index];
        return POSCartItem(
          key: ValueKey(item.product.id),
          item: item,
        );
      },
    );
  }
}