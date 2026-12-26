import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../../core/widgets/smart_text.dart';



class JournalEntryHeaderCard extends StatelessWidget {
  final DateTime selectedDate;
  final TextEditingController refNoController;
  final TextEditingController descriptionController;
  final VoidCallback onPickDate;
  final String Function(DateTime date) formatDate;

  const JournalEntryHeaderCard({
    super.key,
    required this.selectedDate,
    required this.refNoController,
    required this.descriptionController,
    required this.onPickDate,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onPickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'التاريخ',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      child: SmartText(
                        formatDate(selectedDate),
                        style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: refNoController,
                    decoration: const InputDecoration(
                      labelText: 'رقم المرجع',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'البيان العام للقيد',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}