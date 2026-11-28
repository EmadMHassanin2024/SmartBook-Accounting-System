import 'package:smart_book/features/pos/auth_exports.dart';

class POSResponsiveLayout extends StatelessWidget {
  const POSResponsiveLayout({super.key});

  static const double _desktopBreakpoint = 768;
  static const double _floatingBarHeight = 72;
  static const double _floatingBarBottomOffset = 16;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final mobileBottomPadding =
        _floatingBarBottomOffset + _floatingBarHeight + safeBottom + 12;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _desktopBreakpoint) {
          return Stack(
            children: [
              Positioned.fill(
                child: POSProductGrid(bottomPadding: mobileBottomPadding),
              ),
              const PositionedDirectional(
                start: 0,
                end: 0,
                bottom: _floatingBarBottomOffset,
                child: SafeArea(
                  top: false,
                  child: POSFloatingCartBar(),
                ),
              ),
            ],
          );
        }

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
      },
    );
  }
}