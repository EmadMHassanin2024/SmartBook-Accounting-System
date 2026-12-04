import 'package:smart_book/features/pos/auth_exports.dart';

class POSItemInfo extends StatelessWidget {
  final CartItemModel item;

  const POSItemInfo({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final productName = item.product.name;
    final price = item.product.price;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        productName.trim().isNotEmpty
            ? SmartText(
          productName,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          style: const TextStyle(color: Colors.black87),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        )
            : const AppText(
          textKey: LanguageKeys.unnamedProductKey,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          style: TextStyle(color: Colors.black87),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        SmartText(
          '${price.toStringAsFixed(2)} ر.س',
          fontSize: 11,
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ],
    );
  }
}