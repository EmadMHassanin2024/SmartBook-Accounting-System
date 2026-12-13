import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/smart_text.dart';
import '../../journals/models/JournalDetailModel.dart';
import '../logic/journal_entry_cubit.dart';
import '../logic/journal_entry_state.dart';
import '../models/JournalDetailModel.dart';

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
  final TextEditingController _refNoController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  final TextEditingController _debitController = TextEditingController(text: '0.0');
  final TextEditingController _creditController = TextEditingController(text: '0.0');
  final TextEditingController _lineDescController = TextEditingController();

  int _selectedAccountId = 1;
  String _selectedAccountName = 'حساب الصندوق الرئيسي';

  @override
  void dispose() {
    _refNoController.dispose();
    _descriptionController.dispose();
    _debitController.dispose();
    _creditController.dispose();
    _lineDescController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  double _parseAmount(String text) {
    final String clean = text.trim();
    if (clean.isEmpty) return 0.0;
    return double.tryParse(clean) ?? 0.0;
  }

  void _onAddLinePressed(BuildContext context) {
    final double debit = _parseAmount(_debitController.text);
    final double credit = _parseAmount(_creditController.text);
    final String lineDesc = _lineDescController.text.trim();

    final JournalDetailModel detail = JournalDetailModel(
      accountId: _selectedAccountId,
      accountName: _selectedAccountName,
      debit: debit,
      credit: credit,
      description: lineDesc.isEmpty ? null : lineDesc,
    );

    context.read<JournalEntryCubit>().addLine(detail);

    _debitController.text = '0.0';
    _creditController.text = '0.0';
    _lineDescController.clear();
  }

  void _onSubmitJournal(BuildContext context) {
    context.read<JournalEntryCubit>().submitJournalEntry(
      date: _selectedDate,
      refNo: _refNoController.text,
      description: _descriptionController.text,
      businessModule: widget.businessModule,
      entryId: widget.entryId,
    );
  }

  String _formatDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JournalEntryCubit, JournalEntryState>(
      listener: (context, state) {
        if (state is JournalEntrySuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: SmartText(state.message),
              backgroundColor: Colors.green.shade700,
            ),
          );
          _refNoController.clear();
          _descriptionController.clear();
          setState(() => _selectedDate = DateTime.now());
          if (Navigator.canPop(context)) {
            Navigator.pop(context, true);
          }
        } else if (state is JournalEntryFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red.shade700,
              content: SmartText(state.error),
            ),
          );
        }
      },
      builder: (context, state) {
        final JournalEntryCubit cubit = context.read<JournalEntryCubit>();
        final List<JournalDetailModel> lines = cubit.lines;
        final double totalDebit = cubit.totalDebit;
        final double totalCredit = cubit.totalCredit;
        final bool isBalanced = cubit.isBalanced;
        final bool isSubmitting = state is JournalEntrySubmitting;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          appBar: AppBar(
            title: const SmartText(
              'إضافة قيد يومية',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 0.5,
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 12),
              _buildLineComposerCard(context),
              const SizedBox(height: 12),
              _buildLinesListCard(context, lines),
              const SizedBox(height: 12),
              _buildSummaryAndSubmitCard(
                context,
                totalDebit: totalDebit,
                totalCredit: totalCredit,
                isBalanced: isBalanced,
                isSubmitting: isSubmitting,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard() {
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
              'بيانات القيد الأساسية',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'التاريخ',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      child: SmartText(
                        _formatDate(_selectedDate),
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
                    controller: _refNoController,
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
              controller: _descriptionController,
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

  Widget _buildLineComposerCard(BuildContext context) {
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
              'إضافة سطر محاسبي',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              value: _selectedAccountId,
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
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _selectedAccountId = val;
                  _selectedAccountName = 'حساب الصندوق الرئيسي';
                });
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _debitController,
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
                    controller: _creditController,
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
              controller: _lineDescController,
              decoration: const InputDecoration(
                labelText: 'البيان التفصيلي للسطر',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => _onAddLinePressed(context),
              icon: const Icon(Icons.add),
              label: const SmartText('إضافة السطر للقيد'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinesListCard(
      BuildContext context,
      List<JournalDetailModel> lines,
      ) {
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
            SmartText(
              'سطور القيد (${lines.length})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            if (lines.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SmartText(
                    'لم تتم إضافة سطور بعد.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...List.generate(lines.length, (index) {
                final JournalDetailModel item = lines[index];
                final String lineDesc = item.description?.trim() ?? '';

                return Container(
                  key: ValueKey('line_${index}_${item.accountId}'),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    title: SmartText(
                      item.accountName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: SmartText(
                      lineDesc.isEmpty ? 'بدون بيان تفصيلي' : lineDesc,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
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
                          onPressed: () =>
                              context.read<JournalEntryCubit>().removeLine(index),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryAndSubmitCard(
      BuildContext context, {
        required double totalDebit,
        required double totalCredit,
        required bool isBalanced,
        required bool isSubmitting,
      }) {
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SmartText(
                      'إجمالي المدين',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SmartText(
                      totalDebit.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Icon(
                  isBalanced ? Icons.check_circle : Icons.error_outline,
                  color: isBalanced ? Colors.green : Colors.orange,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SmartText(
                      'إجمالي الدائن',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SmartText(
                      totalCredit.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor:
                  isBalanced ? AppColors.primaryBlue : Colors.grey.shade400,
                ),
                onPressed: (isBalanced && !isSubmitting)
                    ? () => _onSubmitJournal(context)
                    : null,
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
      ),
    );
  }
}
