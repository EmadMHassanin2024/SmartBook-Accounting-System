import 'package:smart_book/features/pos/auth_exports.dart';




class POSFloatingCartBar extends StatelessWidget {
  const POSFloatingCartBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PosCubit, PosState>(
      buildWhen: shouldRebuildFloatingCartBar,
      builder: (context, state) {
        if (state is! PosLoaded || state.cartItems.isEmpty) {
          return const SizedBox.shrink();
        }

        final totalQuantity = calculateTotalCartQuantity(state.cartItems);

        return Container(
          height: 60,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(15),
          ),
          child: ListTile(
            leading: POSFloatingCartBadgeIcon(totalQuantity: totalQuantity),
            title:SmartText(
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
      },
    );
  }
}