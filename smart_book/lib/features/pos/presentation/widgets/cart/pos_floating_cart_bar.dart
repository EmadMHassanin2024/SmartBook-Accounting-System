import 'package:smart_book/features/pos/auth_exports.dart';
import 'package:smart_book/features/pos/presentation/screens/pos_cart_details.dart';

class POSFloatingCartBar extends StatelessWidget {
  const POSFloatingCartBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PosCubit, PosState>(
      buildWhen: (previous, current) {
        if (previous is PosLoaded && current is PosLoaded) {
          return previous.cartItems != current.cartItems ||
              previous.totalAmount != current.totalAmount;
        }
        return previous.runtimeType != current.runtimeType;
      },
      builder: (context, state) {
        if (state is PosLoaded && state.cartItems.isNotEmpty) {
          final totalQuantity = state.cartItems.fold<int>(
            0,
                (sum, item) => sum + item.quantity,
          );

          return Container(
            height: 60,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              leading: SizedBox(
                width: 32,
                height: 32,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Center(
                      child: Icon(Icons.shopping_cart, color: Colors.white),
                    ),
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: AppText.raw(
                          '$totalQuantity',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              title: AppText.raw(
                '${state.totalAmount.toStringAsFixed(2)} ر.س',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 16,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const POSCartDetailsScreen(),
                  ),
                );
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}