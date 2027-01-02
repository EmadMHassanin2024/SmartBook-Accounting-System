
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../core/packages.dart';
import 'journal_detail_state.dart';

class JournalDetailCubit extends Cubit<JournalDetailState> {
  JournalDetailCubit({List<JournalDetailModel> initialDetails = const []})
      : super(
    JournalDetailState(
      details: List.unmodifiable(initialDetails),
      totalDebit: calculateTotalDebit(initialDetails),
      totalCredit: calculateTotalCredit(initialDetails),
    ),
  );

  static double _sanitizeAmount(double value) {
    if (value.isNaN || value.isInfinite) return 0.0;
    return value;
  }

  static double calculateTotalDebit(List<JournalDetailModel> details) {
    final double sum = details.fold<double>(
      0.0,
          (sum, item) => sum + _sanitizeAmount(item.debit),
    );
    return double.parse(sum.toStringAsFixed(4));
  }

  static double calculateTotalCredit(List<JournalDetailModel> details) {
    final double sum = details.fold<double>(
      0.0,
          (sum, item) => sum + _sanitizeAmount(item.credit),
    );
    return double.parse(sum.toStringAsFixed(4));
  }

  void loadDetails(List<JournalDetailModel> details) {
    if (isClosed) return;
    final List<JournalDetailModel> safeDetails = List.unmodifiable(details);
    emit(
      state.copyWith(
        details: safeDetails,
        totalDebit: calculateTotalDebit(safeDetails),
        totalCredit: calculateTotalCredit(safeDetails),
      ),
    );
  }
}