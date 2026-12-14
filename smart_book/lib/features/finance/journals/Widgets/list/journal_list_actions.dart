import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../accounting/logic/journal_entry_cubit.dart';
import '../../../accounting/screens/journal_entry_screen.dart';
import '../../logic/JournalListCubit.dart';
import '../../models/JournalModel.dart';
import '../../Screans/JournalDetailScreen.dart';
import '../shared/journal_dialogs.dart';



class JournalListActions {
  static Future<void> refresh(
      BuildContext context, {
        String? businessModule,
        bool showLoading = false,
      }) async {
    final cubit = context.read<JournalListCubit>();
    await cubit.fetchJournals(
      showLoading: showLoading,
      currentActivityName: cubit.activityName,
      businessModule: businessModule,
    );
  }

  static Future<void> openDetails(
      BuildContext context,
      JournalModel journal, {
        String? businessModule,
      }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JournalDetailScreen(journal: journal),
      ),
    );

    if (!context.mounted) return;
    await refresh(
      context,
      businessModule: businessModule,
      showLoading: false,
    );
  }

  static Future<void> openCreateEntry(
      BuildContext context, {
        String? businessModule,
      }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider<JournalEntryCubit>(
          create: (_) => JournalEntryCubit(),
          child: const JournalEntryScreen(),
        ),
      ),
    );

    if (!context.mounted) return;
    await refresh(
      context,
      businessModule: businessModule,
      showLoading: false,
    );
  }

  static Future<void> deleteJournal(
      BuildContext context,
      int entryId,
      ) async {
    final bool confirmed = await showDeleteJournalDialog(context);
    if (!confirmed || !context.mounted) return;
    await context.read<JournalListCubit>().deleteJournal(entryId);
  }
}