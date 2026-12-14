import 'package:smart_book/features/pos/auth_exports.dart';

import 'MobilePOSLayout.dart';
import 'desktop_pos_layout.dart';

/// يوزع واجهة نقطة البيع بين شاشات الجوال والشاشات الواسعة.
class POSResponsiveLayout extends StatelessWidget {
  const POSResponsiveLayout({super.key});

  static const double _desktopBreakpoint = 768;
  static const double _floatingBarHeight = 72;
  static const double _floatingBarBottomOffset = 16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _desktopBreakpoint) {
          return const MobilePOSLayout(
            floatingBarHeight: _floatingBarHeight,
            floatingBarBottomOffset: _floatingBarBottomOffset,
          );
        }

        return const DesktopPOSLayout();
      },
    );
  }
}