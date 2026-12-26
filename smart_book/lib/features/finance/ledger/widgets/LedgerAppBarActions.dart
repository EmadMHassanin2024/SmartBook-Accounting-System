// لعزل منطق الـ AppBar (التاريخ والـ PDF).
import '../../../../core/packages.dart';

class LedgerAppBarActions extends StatelessWidget {
  final ValueChanged<DateTimeRange?> onDateRangeSelected;
  final VoidCallback onExportPdf;
  final bool isExportEnabled;

  const LedgerAppBarActions({
    super.key,
    required this.onDateRangeSelected,
    required this.onExportPdf,
    required this.isExportEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'تحديد الفترة',
          icon: const Icon(Icons.date_range),
          onPressed: () async {
            final now = DateTime.now();
            final range = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
              initialDateRange: DateTimeRange(
                start: DateTime(now.year, 1, 1),
                end: DateTime(now.year, 12, 31),
              ),
            );
            if (range != null && context.mounted) {
              onDateRangeSelected(range);
            }
          },
        ),
        IconButton(
          tooltip: 'تصدير PDF',
          icon: const Icon(Icons.picture_as_pdf),
          onPressed: isExportEnabled ? onExportPdf : null,
        ),
      ],
    );
  }
}