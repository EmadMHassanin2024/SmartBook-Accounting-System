// واجهة إدخال سطر محاسبي واحد داخل القيد اليومي

import 'package:flutter/services.dart';
import 'package:smart_book/features/finance/journals/journal_exports.dart';

class JournalEntryLineComposerCard extends StatelessWidget {
  final int? selectedAccountId;
  final ValueChanged<int?> onAccountChanged;
  final VoidCallback? onOpenAccountsList;
  final TextEditingController debitController;
  final TextEditingController creditController;
  final TextEditingController lineDescController;
  final VoidCallback onAddLine;

  const JournalEntryLineComposerCard({
    super.key,
    required this.selectedAccountId,
    required this.onAccountChanged,
    this.onOpenAccountsList,
    required this.debitController,
    required this.creditController,
    required this.lineDescController,
    required this.onAddLine,
  });

  List<AccountModel> _deduplicateAccounts(List<AccountModel> source) {
    final Map<int, AccountModel> uniqueById = <int, AccountModel>{};
    for (final account in source) {
      uniqueById[account.accountId] = account;
    }
    return uniqueById.values.toList();
  }

  double _parseAmount(String raw) {
    final String clean = raw.trim().replaceAll(',', '.');
    if (clean.isEmpty) return 0.0;
    return double.tryParse(clean) ?? 0.0;
  }

  void _handleAddPressed(BuildContext context) {
    if (selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: SmartText('يرجى اختيار الحساب أولاً.')),
      );
      return;
    }

    final double debit = _parseAmount(debitController.text);
    final double credit = _parseAmount(creditController.text);

    if (debit <= 0 && credit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: SmartText('أدخل مبلغاً في المدين أو الدائن.')),
      );
      return;
    }

    if (debit > 0 && credit > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: SmartText('لا يمكن إدخال مدين ودائن في نفس السطر.'),
        ),
      );
      return;
    }

    onAddLine();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccountCubit, AccountState>(
      builder: (context, state) {
        final List<AccountModel> accounts = state is AccountLoaded
            ? _deduplicateAccounts(state.accounts)
            : const <AccountModel>[];

        final bool hasSelected = selectedAccountId != null &&
            accounts.any((a) => a.accountId == selectedAccountId);
        final int? effectiveValue = hasSelected ? selectedAccountId : null;

        final bool isLoading = state is AccountLoading;
        final String? errorMessage =
        state is AccountError ? state.message : null;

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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SmartText(
                      'إضافة حركة سطر محاسبي',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    if (onOpenAccountsList != null)
                      TextButton.icon(
                        onPressed: onOpenAccountsList,
                        icon: const Icon(Icons.account_tree_outlined, size: 18),
                        label: const SmartText('دليل الحسابات'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  key: ValueKey<int?>(effectiveValue),
                  initialValue: effectiveValue,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'الحساب',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: isLoading
                        ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                        : null,
                  ),
                  hint: SmartText(
                    isLoading ? 'جاري تحميل الحسابات...' : 'اختر الحساب',
                  ),
                  items: accounts
                      .map(
                        (account) => DropdownMenuItem<int>(
                      value: account.accountId,
                      child: SmartText(
                        '${account.accountCode} - ${account.accountName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                      .toList(),
                  onChanged:
                  isLoading || accounts.isEmpty ? null : onAccountChanged,
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: SmartText(
                          errorMessage,
                          color: Colors.red.shade700,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.read<AccountCubit>().fetchAccounts(),
                        child: const SmartText('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ] else if (!isLoading && accounts.isEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SmartText(
                        'لا توجد حسابات متاحة حالياً',
                        color: Colors.grey,
                      ),
                      TextButton(
                        onPressed: () =>
                            context.read<AccountCubit>().fetchAccounts(),
                        child: const SmartText('تحديث'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: debitController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*[\.,]?\d{0,2}'),
                          ),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'مدين',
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
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*[\.,]?\d{0,2}'),
                          ),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'دائن',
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
                    labelText: 'شرح السطر (اختياري)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _handleAddPressed(context),
                  icon: const Icon(Icons.add),
                  label: const SmartText('إضافة السطر'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}