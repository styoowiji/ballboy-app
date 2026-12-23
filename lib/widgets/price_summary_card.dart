import 'package:flutter/material.dart';

import '../utils/formatters.dart';

class PriceSummaryCard extends StatelessWidget {
  final int total;
  final int dp;
  final int sisa;
  final String? subtitle;

  const PriceSummaryCard({
    super.key,
    required this.total,
    required this.dp,
    required this.sisa,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rincian Biaya',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            _row('Total Biaya', AppFormatters.rupiah(total), isBold: true),
            const SizedBox(height: 8),
            _row(
              'DP 30% (dibayar di muka)',
              AppFormatters.rupiah(dp),
              valueColor: theme.colorScheme.primary,
              isBold: true,
            ),
            const Divider(height: 20),
            _row(
              'Sisa Bayar (setelah selesai)',
              AppFormatters.rupiah(sisa),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? Colors.grey.shade900,
          ),
        ),
      ],
    );
  }
}
