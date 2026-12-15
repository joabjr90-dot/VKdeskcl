import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';
import '../../services/services.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/page_body.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';
import '../orders/order_card.dart';

class DesignCenterPage extends StatefulWidget {
  const DesignCenterPage({super.key});

  @override
  State<DesignCenterPage> createState() => _DesignCenterPageState();
}

class _DesignCenterPageState extends State<DesignCenterPage> {
  final Stream<List<WorkOrder>> _orders = Services.orders.watch();

  Future<void> _claim(WorkOrder order) => runWithFeedback(
        context,
        () => Services.orders.claim(
          order.id,
          uid: Services.auth.uid,
          name: Services.auth.displayName,
        ),
        success: 'Pedido asignado a tu cuenta',
      );

  Future<void> _finish(WorkOrder order) => runWithFeedback(
        context,
        () => Services.orders.finishDesign(order.id, uid: Services.auth.uid),
        success: 'Diseño marcado como terminado',
      );

  Future<void> _release(WorkOrder order) async {
    final ok = await confirmDialog(
      context,
      title: 'Soltar pedido',
      message: 'El pedido volverá a quedar disponible para otros diseñadores.',
      confirmLabel: 'Soltar',
    );
    if (!ok || !mounted) return;
    await runWithFeedback(
      context,
      () => Services.orders.release(order.id, uid: Services.auth.uid),
      success: 'Pedido liberado',
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<WorkOrder>>(
        stream: _orders,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(message: friendlyError(snap.error!));
          if (!snap.hasData) {
            return const LoadingView(label: 'Sincronizando Centro de Diseño…');
          }

          final uid = Services.auth.uid;
          final all = snap.data!;
          final available =
              all.where((o) => o.status == OrderStatus.unassigned).toList();
          final mine = all
              .where((o) => o.status == OrderStatus.designing && o.isDesignedBy(uid))
              .toList();
          final finished = all
              .where((o) =>
                  (o.status == OrderStatus.designed ||
                      o.status == OrderStatus.delivered) &&
                  o.isDesignedBy(uid))
              .length;

          return PageBody(
            children: [
              const SectionHeader(
                'Centro de Diseño',
                subtitle: 'Toma un trabajo y registra tu avance',
                large: true,
              ),
              StatGrid(children: [
                StatCard(
                  title: 'Disponibles',
                  value: '${available.length}',
                  icon: Icons.inbox_outlined,
                  color: AppColors.violet,
                ),
                StatCard(
                  title: 'En tus manos',
                  value: '${mine.length}',
                  icon: Icons.draw_outlined,
                  color: AppColors.sky,
                ),
                StatCard(
                  title: 'Terminados por ti',
                  value: '$finished',
                  icon: Icons.task_alt,
                  color: AppColors.mint,
                ),
              ]),
              const SectionHeader(
                'Mis trabajos en proceso',
                subtitle: 'Marca como terminado al concluir',
              ),
              if (mine.isEmpty)
                const EmptyState(
                  icon: Icons.draw_outlined,
                  title: 'No tienes trabajos asignados',
                  subtitle: 'Toma uno de los pedidos disponibles.',
                ),
              for (final order in mine)
                OrderCard(
                  order: order,
                  actions: [
                    TextButton(
                      onPressed: () => _release(order),
                      child: const Text('Soltar'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _finish(order),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Terminar diseño'),
                    ),
                  ],
                ),
              const SectionHeader(
                'Pedidos disponibles',
                subtitle: 'Cualquier diseñador puede tomar uno',
              ),
              if (available.isEmpty)
                const EmptyState(
                  icon: Icons.check_circle_outline,
                  title: 'Todo está asignado',
                  subtitle: 'Cuando haya nuevos pedidos aparecerán aquí.',
                ),
              for (final order in available)
                OrderCard(
                  order: order,
                  actions: [
                    FilledButton(
                      onPressed: () => _claim(order),
                      child: const Text('Tomar pedido'),
                    ),
                  ],
                ),
            ],
          );
        },
      );
}
