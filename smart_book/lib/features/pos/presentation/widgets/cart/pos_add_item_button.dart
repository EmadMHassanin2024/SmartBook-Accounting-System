import 'package:smart_book/features/pos/auth_exports.dart';

class POSAddItemButton extends StatelessWidget {
  final ProductModel product;
  final bool compact;

  const POSAddItemButton({
    super.key,
    required this.product,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PosCubit>();
    final buttonHeight = compact ? 32.0 : 36.0;

    return SizedBox(
      width: double.infinity,
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: product.stock > 0 ? () => cubit.addToCart(product) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const AppText(
          textKey: LanguageKeys.add,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}