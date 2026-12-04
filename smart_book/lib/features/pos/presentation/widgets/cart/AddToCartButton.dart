import 'package:smart_book/features/pos/auth_exports.dart';

class AddToCartButton extends StatelessWidget {
  final ProductModel product;

  const AddToCartButton({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PosCubit>();

    return SizedBox(
      width: double.infinity,
      height: 34,
      child: ElevatedButton(
        onPressed: product.stock > 0 ? () => cubit.addToCart(product) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          padding: EdgeInsets.zero,
        ),
        child: const AppText(
          textKey: LanguageKeys.add,
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}