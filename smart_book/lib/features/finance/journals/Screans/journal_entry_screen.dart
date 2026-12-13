import 'package:smart_book/features/finance/journals/journal_exports.dart';

class JournalEntryScreen extends StatefulWidget {
  final String? businessModule;
  final int? entryId;

  const JournalEntryScreen({
    super.key,
    this.businessModule,
    this.entryId,
  });

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  late final JournalEntryFormControllers _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = JournalEntryFormControllers();
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return JournalEntryListener(
      controllers: _controllers,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: const JournalEntryAppBar(),
        body: JournalEntryBody(
          controllers: _controllers,

        ),
      ),
    );
  }
}