import 'package:smart_book/features/pos/auth_exports.dart';

class POSProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  const POSProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = product.imagePath.trim().isNotEmpty;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: hasImage
                        ? Image.network(
                      product.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const POSProductImagePlaceholder(),
                    )
                        : const POSProductImagePlaceholder(),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppText(
                            textKey: LanguageKeys.remainingKey,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          SmartText(
                            product.stock.toString(),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SmartText(
                    product.name,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  SmartText(
                    '${product.price.toStringAsFixed(2)} ر.س',
                    fontWeight: FontWeight.bold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.primaryBlue),
                  ),
                  const SizedBox(height: 6),
                  CartQuantityControls(product: product),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}