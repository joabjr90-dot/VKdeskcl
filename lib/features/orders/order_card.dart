import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/order.dart';
import '../../widgets/status_pill.dart';

/// Tarjeta de un pedido. Acepta botones de acción opcionales.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.actions = const []});

  final WorkOrder order;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final created = order.createdAt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(order.status.icon, color: order.status.color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.client,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(status: order.status),
              ],
            ),
            if (order.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(order.description),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _Meta(Icons.payments_outlined, formatMoney(order.price), AppColors.mint),
                if (order.phone.isNotEmpty)
                  _Meta(Icons.phone_outlined, order.phone),
                if (order.designerName.isNotEmpty)
                  _Meta(Icons.brush_outlined, order.designerName),
                if (created != null) _Meta(Icons.event_outlined, formatDate(created)),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(spacing: 8, runSpacing: 8, children: actions),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text, [this.color = AppColors.muted]);

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(text, style: TextStyle(color: color, fontSize: 13)),
        ],
      );
}
