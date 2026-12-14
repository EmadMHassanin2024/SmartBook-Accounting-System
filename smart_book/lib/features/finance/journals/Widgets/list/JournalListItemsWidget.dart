import 'package:flutter/material.dart';

import '../../models/JournalModel.dart';
import 'journal_card_widget.dart';

/// يعرض قائمة القيود المحاسبية القابلة للسحب للتحديث.
class JournalListItemsWidget extends StatelessWidget {
  final List<JournalModel> journals;
  final Future<void> Function({bool showLoading}) onRefresh;
  final void Function(JournalModel journal) onJournalTap;
  final void Function(int entryId) onDeleteJournal;

  const JournalListItemsWidget({
    super.key,
    required this.journals,
    required this.onRefresh,
    required this.onJournalTap,
    required this.onDeleteJournal,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => onRefresh(showLoading: false),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: journals.length,
        itemBuilder: (context, index) {
          final JournalModel journal = journals[index];
          return JournalCardWidget(
            journal: journal,
            onTap: () => onJournalTap(journal),
            onDelete: () => onDeleteJournal(journal.entryId),
          );
        },
      ),
    );
  }
}