import 'package:flutter/material.dart';

import '../../../../../core/widgets/smart_text.dart';


class JournalEntryLineComposerCard extends StatelessWidget {
  final int selectedAccountId;
  final ValueChanged<int?> onAccountChanged;
  final TextEditingController debitController;
  final TextEditingController creditController;
  final TextEditingController lineDescController;
  final VoidCallback onAddLine;

  const JournalEntryLineComposerCard({
    super.key,
    required this.selectedAccountId,
    required this.onAccountChanged,
    required this.debitController,
    required this.creditController,
    required this.lineDescController,
    required this.onAddLine,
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SmartText(
              'إضافة حركة سطر محاسبي',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              value: selectedAccountId,
              decoration: const InputDecoration(
                labelText: 'الحساب',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: 1,
                  child: SmartText('حساب الصندوق الرئيسي'),
                ),
              ],
              onChanged: onAccountChanged,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: debitController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'المدين (Debit)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: creditController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'الدائن (Credit)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: lineDescController,
              decoration: const InputDecoration(
                labelText: 'البيان التفصيلي',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onAddLine,
              icon: const Icon(Icons.add),
              label: const SmartText('إضافة للجدول'),
            ),
          ],
        ),
      ),
    );
  }
}