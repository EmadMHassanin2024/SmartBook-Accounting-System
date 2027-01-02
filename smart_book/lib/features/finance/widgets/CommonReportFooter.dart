import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class CommonReportFooter extends StatelessWidget {
  final List totals;

  const CommonReportFooter({
    super.key,
    required this.totals,
  });

  Widget _buildTitleWidget(dynamic rawTitle) {
    if (rawTitle is Widget) {
      return rawTitle;
    }
    return Text(
      rawTitle?.toString() ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade300,
            width: 1.5,
          ),
        ),
      ),
      child: Row(
        children: totals.map((item) {
          final color = (item['color'] as Color?) ?? AppColors.primaryBlue;
          final icon = item['icon'] as IconData?;
          final valueText = item['value']?.toString() ?? '0.00';

          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: color.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null)
                    Icon(
                      icon,
                      color: color,
                      size: 20,
                    ),
                  const SizedBox(height: 6),
                  _buildTitleWidget(item['title']),
                  const SizedBox(height: 8),
                  Text(
                    valueText,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}