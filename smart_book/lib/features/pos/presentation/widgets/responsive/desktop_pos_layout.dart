import 'package:smart_book/features/pos/auth_exports.dart';

/// يعرض تخطيط نقطة البيع للشاشات الواسعة بتقسيم المنتجات والسلة جنباً إلى جنب.
class DesktopPOSLayout extends StatelessWidget {
  const DesktopPOSLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          flex: 3,
          child: POSProductGrid(),
        ),
        Expanded(
          flex: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              border: BorderDirectional(
                start: BorderSide(color: Colors.grey, width: 0.2),
              ),
            ),
            child: POSDesktopCartPanel(),
          ),
        ),
      ],
    );
  }
}