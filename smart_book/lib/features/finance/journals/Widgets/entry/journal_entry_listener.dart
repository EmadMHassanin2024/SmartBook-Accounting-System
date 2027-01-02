import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';

class JournalEntryListener extends StatelessWidget {
  final JournalEntryFormControllers controllers;
  final Widget child;

  const JournalEntryListener({
    super.key,
    required this.controllers,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<JournalEntryCubit, JournalEntryState>(
      listenWhen: (previous, current) =>
      previous.status != current.status &&
          (current.status == JournalEntryStatus.success ||
              current.status == JournalEntryStatus.failure),
      listener: (context, state) {
        final String message = state.feedbackMessage ?? '';

        if (state.status == JournalEntryStatus.success) {
          if (message.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: SmartText(message)),
            );
          }
          controllers.resetHeaderInputs();
        } else if (state.status == JournalEntryStatus.failure) {
          if (message.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red.shade700,
                content: SmartText(message),
              ),
            );
          }
        }
      },
      child: child,
    );
  }
}