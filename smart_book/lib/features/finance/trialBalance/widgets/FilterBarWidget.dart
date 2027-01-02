import '../../../../core/packages.dart';
import 'package:smart_book/features/finance/trialBalance/export-Trail balance.dart';

class FilterBarWidget extends StatelessWidget {


  const FilterBarWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('yyyy-MM-dd');

    return BlocBuilder<TrialBalanceCubit, TrialBalanceState>(
      builder: (context, state) {
        final activeDate = switch (state) {
          TrialBalanceLoaded(:final selectedDate) => selectedDate,
          _ => context.read<TrialBalanceCubit>().selectedDate,
        };

        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 16,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                     const AppText(
                      textKey: LanguageKeys.reportDateKey,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Flexible(
                      child: SmartText(
                        ': ${formatter.format(activeDate)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _pickDate(context, activeDate),
                icon: const Icon(Icons.edit, size: 14),
                label:  const AppText(
                  textKey: LanguageKeys.changeDateKey,
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> _pickDate(BuildContext context, DateTime currentDate) async {
  final cubit = context.read<TrialBalanceCubit>();
  final picked = await showDatePicker(
    context: context,
    initialDate: currentDate,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );
  if (picked != null && context.mounted) {
    await cubit.changeDate(picked);
  }
}