

import 'package:smart_book/features/pos/presentation/widgets/summary/pos_summary_panel.dart';

import '../../../../../core/packages.dart';
import '../../../logic/PosState.dart';

class POSCartSummarySection extends StatelessWidget {
  final PosLoaded state;

  const POSCartSummarySection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return POSSummaryPanel(
      subTotal: state.subTotal,
      vatAmount: state.vatAmount,
      totalAmount: state.totalAmount,
    );
  }
}