
import 'dart:async';

import '../../../../core/packages.dart';

class LedgerAppBarActions extends StatelessWidget {
  final ValueChanged<DateTimeRange?> onDateRangeSelected;
  final VoidCallback onExportPdf;
  final bool isExportEnabled;
  final DateTimeRange? initialDateRange;

  static final DateTime _firstDate = DateTime(2020);
  static final DateTime _lastDate = DateTime(2100);

  const LedgerAppBarActions({
    super.key,
    required this.onDateRangeSelected,
    required this.onExportPdf,
    required this.isExportEnabled,
    this.initialDateRange,
  });

  DateTimeRange _defaultRange() {
    final now = DateTime.now();
    return DateTimeRange(
      start: DateTime(now.year, 1, 1),
      end: DateTime(now.year, 12, 31),
    );
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: _firstDate,
      lastDate: _lastDate,
      initialDateRange: initialDateRange ?? _defaultRange(),
    );

    if (range == null || !context.mounted) return;
    onDateRangeSelected(range);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: LanguageKeys.selectPeriodKey,
          icon: const Icon(Icons.date_range),
          onPressed: () => unawaited(_pickDateRange(context)),
        ),
        IconButton(
          tooltip: LanguageKeys.exportPdfKey,
          icon: const Icon(Icons.picture_as_pdf),
          onPressed: isExportEnabled ? onExportPdf : null,
        ),
      ],
    );
  }
}