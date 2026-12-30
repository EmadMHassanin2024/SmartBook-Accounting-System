import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../../core/widgets/smart_text.dart';
import '../../models/JournalDetailModel.dart';


class JournalEntryLinesList extends StatelessWidget {
  final List<JournalDetailModel> lines;
  final ValueChanged<int> onRemoveLine;

  const JournalEntryLinesList({
    super.key,
    required this.lines,
    required this.onRemoveLine,
  });

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: SmartText(
            'لا توجد أسطر تفصيلية مضافة.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: List.generate(lines.length, (index) {
        final JournalDetailModel item = lines[index];
        final String lineDesc = item.description?.trim() ?? '';

        return Card(
          key: ValueKey('line_${index}_${item.accountId}'),
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: ListTile(
            title: SmartText(
              item.accountName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            subtitle: SmartText(
              lineDesc.isEmpty ? 'بدون شرح تفصيلي' : lineDesc,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (item.debit > 0)
                      SmartText(
                        'مدين: ${item.debit.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    if (item.credit > 0)
                      SmartText(
                        'دائن: ${item.credit.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  onPressed: () => onRemoveLine(index),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}