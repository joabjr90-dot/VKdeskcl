import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/order_status.dart';

extension OrderStatusStyle on OrderStatus {
  Color get color => switch (this) {
        OrderStatus.unassigned => AppColors.amber,
        OrderStatus.designing => AppColors.sky,
        OrderStatus.designed => AppColors.mint,
        OrderStatus.delivered => AppColors.violet,
      };

  IconData get icon => switch (this) {
        OrderStatus.unassigned => Icons.hourglass_empty_rounded,
        OrderStatus.designing => Icons.draw_outlined,
        OrderStatus.designed => Icons.task_alt_rounded,
        OrderStatus.delivered => Icons.local_shipping_outlined,
      };
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: status.color.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          status.label,
          style: TextStyle(
            color: status.color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
