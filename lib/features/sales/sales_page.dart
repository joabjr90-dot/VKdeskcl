import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/sale.dart';
import '../../models/sales_stats.dart';
import '../../services/services.dart';
import '../../widgets/page_body.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final Stream<List<Sale>> _sales = Services.sales.watch();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Sale>>(
        stream: _sales,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(message: friendlyError(snap.error!));
          if (!snap.hasData) return const LoadingView(label: 'Calculando estadísticas…');

          final sales = snap.data!;
          final stats = SalesStats.from(sales);
          final now = DateTime.now();
          final top = stats.topProducts.take(8).toList();
          final bestRevenue = top.fold<double>(
            0,
            (max, p) => p.revenue > max ? p.revenue : max,
          );

          return PageBody(
            bottomPadding: 96,
            children: [
              const SectionHeader(
                'Ventas y estadísticas',
                subtitle: 'Resumen calculado a partir de las ventas registradas',
                large: true,
              ),
              StatGrid(children: [
                StatCard(
                  title: 'Ingresos acumulados',
                  value: formatMoney(stats.total),
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppColors.mint,
                ),
                StatCard(
                  title: 'Ingresos de ${now.year}',
                  value: formatMoney(stats.yearTotal),
                  icon: Icons.calendar_month_outlined,
                  color: AppColors.violet,
                ),
                StatCard(
                  title: 'Ingresos del mes',
                  value: formatMoney(stats.monthTotal),
                  icon: Icons.trending_up,
                  color: AppColors.amber,
                ),
                StatCard(
                  title: 'Unidades vendidas',
                  value: '${stats.units}',
                  icon: Icons.shopping_bag_outlined,
                  color: AppColors.sky,
                ),
              ]),
              const SectionHeader(
                'Productos más vendidos',
                subtitle: 'Ordenados por unidades vendidas',
              ),
              if (top.isEmpty)
                const EmptyState(
                  icon: Icons.query_stats,
                  title: 'Sin datos de ventas',
                  subtitle: 'Registra ventas para generar estadísticas.',
                ),
              for (final product in top)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.local_mall_outlined,
                                color: AppColors.violet, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              formatMoney(product.revenue),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${product.units} unidades',
                          style: const TextStyle(color: AppColors.muted, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: bestRevenue == 0 ? 0 : product.revenue / bestRevenue,
                            minHeight: 6,
                            backgroundColor: AppColors.panelHigh,
                            color: AppColors.violet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SectionHeader(
                'Historial reciente',
                subtitle: 'Últimas ventas registradas',
              ),
              if (sales.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Todavía no hay ventas',
                  subtitle: 'Pulsa “Registrar venta” para guardar la primera.',
                ),
              for (final sale in sales.take(20))
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.payments_outlined),
                    title: Text(sale.product),
                    subtitle: Text(_saleSubtitle(sale)),
                    trailing: Text(
                      formatMoney(sale.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.mint,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );

  String _saleSubtitle(Sale sale) {
    final parts = <String>[
      '${sale.quantity} × ${formatMoney(sale.unitPrice)}',
      sale.client.isEmpty ? 'Venta mostrador' : sale.client,
      if (sale.createdAt != null) formatDateTime(sale.createdAt!),
    ];
    return parts.join(' · ');
  }
}
