import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/smart_text.dart';

class JournalEntrySummaryBar extends StatelessWidget {
  final double totalDebit;
  final double totalCredit;
  final bool isBalanced;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const JournalEntrySummaryBar({
    super.key,
    required this.totalDebit,
    required this.totalCredit,
    required this.isBalanced,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SmartText(
                      'المدين',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SmartText(
                      totalDebit.toStringAsFixed(2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  isBalanced
                      ? Icons.check_circle_outline
                      : Icons.error_outline,
                  color: isBalanced ? Colors.green : Colors.orange,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SmartText(
                      'الدائن',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SmartText(
                      totalCredit.toStringAsFixed(2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor:
                isBalanced ? AppColors.primaryBlue : Colors.grey.shade400,
              ),
              onPressed: (isBalanced && !isSubmitting) ? onSubmit : null,
              child: isSubmitting
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const SmartText('ترحيل واعتماد القيد'),
            ),
          ),
        ],
      ),
    );
  }
}