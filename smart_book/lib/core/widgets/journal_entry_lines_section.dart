import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../features/auth/auth_exports.dart';

/// يعرض قسم سطور القيد المحاسبي عند تغيّر قائمة السطور.
class JournalEntryLinesSection extends StatelessWidget {
  const JournalEntryLinesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<JournalEntryCubit, JournalEntryState,
        List<JournalDetailModel>>(
      selector: (state) => state.lines,
      builder: (context, lines) {
        return JournalEntryLinesList(
          lines: lines,
          onRemoveLine: context.read<JournalEntryCubit>().removeLine,
        );
      },
    );
  }
}