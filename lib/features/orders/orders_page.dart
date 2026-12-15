import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';
import '../../services/services.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/page_body.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';
import 'order_card.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final Stream<List<WorkOrder>> _orders = Services.orders.watch();
  final _search = TextEditingController();
  OrderStatus? _filter;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(WorkOrder o) {
    if (_filter != null && o.status != _filter) return false;
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return o.client.toLowerCase().contains(q) ||
        o.description.toLowerCase().contains(q) ||
        o.phone.contains(q);
  }

  Future<void> _deliver(WorkOrder order) async {
    final ok = await confirmDialog(
      context,
      title: 'Marcar como entregado',
      message: 'El pedido de ${order.client} se marcará como entregado.',
      confirmLabel: 'Entregar',
    );
    if (!ok || !mounted) return;
    await runWithFeedback(
      context,
      () => Services.orders.markDelivered(order.id),
      success: 'Pedido entregado',
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<WorkOrder>>(
        stream: _orders,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(message: friendlyError(snap.error!));
          if (!snap.hasData) return const LoadingView(label: 'Cargando pedidos…');

          final all = snap.data!;
          final visible = all.where(_matches).toList();

          int count(OrderStatus s) => all.where((o) => o.status == s).length;

          return PageBody(
            bottomPadding: 96,
            children: [
              const SectionHeader(
                'Pedidos',
                subtitle: 'Seguimiento de clientes y trabajos',
                large: true,
              ),
              TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Buscar por cliente, teléfono o descripción',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('Todos (${all.length})'),
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    for (final status in OrderStatus.values) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('${status.label} (${count(status)})'),
                        selected: _filter == status,
                        onSelected: (_) => setState(() => _filter = status),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (all.isEmpty)
                const EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Todavía no hay pedidos',
                  subtitle: 'Pulsa “Nuevo pedido” para registrar el primero.',
                )
              else if (visible.isEmpty)
                const EmptyState(
                  icon: Icons.search_off,
                  title: 'Sin resultados',
                  subtitle: 'Prueba con otro filtro o búsqueda.',
                ),
              for (final order in visible)
                OrderCard(
                  order: order,
                  actions: [
                    if (order.status == OrderStatus.designed)
                      FilledButton.tonalIcon(
                        onPressed: () => _deliver(order),
                        icon: const Icon(Icons.local_shipping_outlined, size: 18),
                        label: const Text('Marcar entregado'),
                      ),
                  ],
                ),
            ],
          );
        },
      );
}
