import 'package:flutter/material.dart';

import '../utils/constants.dart';

class StatusTimeline extends StatelessWidget {
  final String currentStatus;

  const StatusTimeline({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    final currentIndex = BookingStatus.mainFlow.indexOf(currentStatus);

    if (currentIndex == -1) {
      final color = BookingStatus.colorOf(currentStatus);
      return Card(
        color: BookingStatus.backgroundColorOf(currentStatus),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(BookingStatus.iconOf(currentStatus), color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pesanan $currentStatus',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: color,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentStatus == BookingStatus.ditolak
                          ? 'Pesanan tidak dapat diterima oleh admin.'
                          : 'Pesanan ini telah dibatalkan.',
                      style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alur Pesanan',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ...List.generate(BookingStatus.mainFlow.length, (index) {
              final step = BookingStatus.mainFlow[index];
              final isDone = index < currentIndex;
              final isCurrent = index == currentIndex;
              final isLast = index == BookingStatus.mainFlow.length - 1;
              final color = isCurrent
                  ? BookingStatus.colorOf(step)
                  : (isDone ? const Color(0xFF16A34A) : Colors.grey.shade400);

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isDone || isCurrent ? color : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: color, width: 2),
                        ),
                        child: isDone
                            ? const Icon(Icons.check, size: 13, color: Colors.white)
                            : isCurrent
                                ? const Icon(Icons.circle, size: 8, color: Colors.white)
                                : null,
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 20,
                          color: isDone ? const Color(0xFF16A34A) : Colors.grey.shade300,
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      step,
                      style: TextStyle(
                        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                        color: isCurrent || isDone
                            ? Colors.grey.shade900
                            : Colors.grey.shade500,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
