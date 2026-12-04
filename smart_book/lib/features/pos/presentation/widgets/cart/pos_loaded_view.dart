//رسالة السلة الفارغة
import 'package:flutter/rendering.dart';
import 'package:smart_book/features/pos/auth_exports.dart';

class POSLoadedView extends StatelessWidget {
  final PosLoaded state;

  const POSLoadedView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cartItems = state.cartItems;

    if (cartItems.isEmpty) {
      return const Center(
        child: AppText(
          textKey: LanguageKeys.emptyCartMessage,
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: cartItems.length,

            scrollCacheExtent: const ScrollCacheExtent.pixels(300),
            itemBuilder: (context, index) {
              final item = cartItems[index];

              return POSCartItem(
                key: ValueKey(item.product.id),
                item: item,
              );
            },
          ),
        ),
        POSCartSummarySection(state: state),
      ],
    );
  }
}