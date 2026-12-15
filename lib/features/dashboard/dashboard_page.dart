import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';
import '../../models/sale.dart';
import '../../models/sales_stats.dart';
import '../../services/services.dart';
import '../../widgets/page_body.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_pill.dart';
import '../home/home_tab.dart';
import '../orders/order_form_dialog.dart';
import '../sales/sale_form_dialog.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final Stream<List<WorkOrder>> _orders = Services.orders.watch();
  final Stream<List<Sale>> _sales = Services.sales.watch();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<WorkOrder>>(
        stream: _orders,
        builder: (context, ordersSnap) {
          if (ordersSnap.hasError) {
            return ErrorView(message: friendlyError(ordersSnap.error!));
          }
          if (!ordersSnap.hasData) return const LoadingView();

          return StreamBuilder<List<Sale>>(
            stream: _sales,
            builder: (context, salesSnap) {
              final orders = ordersSnap.data!;
              // Si las ventas aún cargan o fallan, el panel sigue funcionando.
              final stats = salesSnap.hasData
                  ? SalesStats.from(salesSnap.data!)
                  : SalesStats.empty;
              return _content(orders, stats);
            },
          );
        },
      );

  Widget _content(List<WorkOrder> orders, SalesStats stats) {
    int count(OrderStatus s) => orders.where((o) => o.status == s).length;
    final pending =
        orders.where((o) => o.status == OrderStatus.unassigned).take(5).toList();
    final name = Services.auth.displayName.split(RegExp(r'[ @]')).first;

    return PageBody(
      children: [
        SectionHeader(
          'Hola, $name',
          subtitle: 'El estado de tu operación, en tiempo real',
          large: true,
        ),
        StatGrid(children: [
          StatCard(
            title: 'Pendientes de diseño',
            value: '${count(OrderStatus.unassigned)}',
            icon: OrderStatus.unassigned.icon,
            color: OrderStatus.unassigned.color,
          ),
          StatCard(
            title: 'En proceso',
            value: '${count(OrderStatus.designing)}',
            icon: OrderStatus.designing.icon,
            color: OrderStatus.designing.color,
          ),
          StatCard(
            title: 'Diseños terminados',
            value: '${count(OrderStatus.designed)}',
            icon: OrderStatus.designed.icon,
            color: OrderStatus.designed.color,
          ),
          StatCard(
            title: 'Entregados',
            value: '${count(OrderStatus.delivered)}',
            icon: OrderStatus.delivered.icon,
            color: OrderStatus.delivered.color,
          ),
          StatCard(
            title: 'Ventas del mes',
            value: formatMoney(stats.monthTotal),
            icon: Icons.trending_up,
            color: AppColors.mint,
          ),
          StatCard(
            title: 'Pedidos registrados',
            value: '${orders.length}',
            icon: Icons.inventory_2_outlined,
            color: AppColors.violet,
          ),
        ]),
        const SectionHeader('Accesos rápidos'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: const Text('Nuevo pedido'),
              onPressed: () => addOrderFlow(context),
            ),
            ActionChip(
              avatar: const Icon(Icons.point_of_sale, size: 18),
              label: const Text('Registrar venta'),
              onPressed: () => addSaleFlow(context),
            ),
            ActionChip(
              avatar: const Icon(Icons.design_services_outlined, size: 18),
              label: const Text('Centro de diseño'),
              onPressed: () => widget.onNavigate(HomeTab.design),
            ),
          ],
        ),
        SectionHeader(
          'Esperando diseñador',
          subtitle: pending.isEmpty ? null : 'Los más recientes primero',
        ),
        if (pending.isEmpty)
          const EmptyState(
            icon: Icons.check_circle_outline,
            title: 'Nada pendiente',
            subtitle: 'Todos los pedidos tienen diseñador asignado.',
          ),
        for (final order in pending)
          Card(
            child: ListTile(
              leading: const Icon(Icons.hourglass_empty_rounded,
                  color: AppColors.amber),
              title: Text(order.client),
              subtitle: Text(
                order.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Text(
                formatMoney(order.price),
                style: const TextStyle(color: AppColors.mint),
              ),
              onTap: () => widget.onNavigate(HomeTab.design),
            ),
          ),
      ],
    );
  }
}
