import 'package:smart_book/features/pos/auth_exports.dart';

/// يعرض تخطيط نقطة البيع للجوال ويحسب المسافة السفلية عند تغيّر الاعتماديات.
class MobilePOSLayout extends StatefulWidget {
  final double floatingBarHeight;
  final double floatingBarBottomOffset;

  const MobilePOSLayout({
    super.key,
    required this.floatingBarHeight,
    required this.floatingBarBottomOffset,
  });

  @override
  State<MobilePOSLayout> createState() => _MobilePOSLayoutState();
}

class _MobilePOSLayoutState extends State<MobilePOSLayout> {
  late double _mobileBottomPadding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final double safeBottom = MediaQuery.of(context).padding.bottom;
    _mobileBottomPadding = widget.floatingBarBottomOffset +
        widget.floatingBarHeight +
        safeBottom +
        12;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: POSProductGrid(bottomPadding: _mobileBottomPadding),
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: widget.floatingBarBottomOffset,
          child: const SafeArea(
            top: false,
            child: POSFloatingCartBar(),
          ),
        ),
      ],
    );
  }
}