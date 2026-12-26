import 'package:smart_book/features/finance/journals/journal_exports.dart';

class JournalDetailScreen extends StatelessWidget {
  final JournalModel journal;

  const JournalDetailScreen({
    super.key,
    required this.journal,
  });

  @override
  Widget build(BuildContext context) {
    final List<JournalDetailModel> details = journal.details;
    final double totalDebit = JournalDetailCubit.calculateTotalDebit(details);
    final double totalCredit = JournalDetailCubit.calculateTotalCredit(details);

    return Scaffold(
      backgroundColor:  const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('تفاصيل القيد #${journal.entryId}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          JournalHeader(
            description: journal.description,
            businessModule: journal.businessModule,
            referenceNo: journal.referenceNo,
            totalDebit: totalDebit,
            totalCredit: totalCredit,
          ),
          Expanded(
            child: details.isEmpty
                ? const EmptyDetailsWidget()
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: details.length,
              itemBuilder: (context, index) {
                return JournalDetailCard(detail: details[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}