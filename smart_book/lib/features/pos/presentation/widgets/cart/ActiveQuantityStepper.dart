//يعرض أزرار الإنقاص والزيادة
import 'package:smart_book/features/pos/auth_exports.dart';

class ActiveQuantityStepper extends StatelessWidget {
  final ProductModel product;
  final int quantity;

  const ActiveQuantityStepper({
    super.key,
    required this.product,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PosCubit>();

    return SizedBox(
      height: 34,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.remove, size: 20),
            onPressed: () => cubit.decreaseCartItem(product),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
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
}