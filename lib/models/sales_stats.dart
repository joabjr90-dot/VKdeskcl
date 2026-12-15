import 'sale.dart';

class ProductStat {
  const ProductStat({
    required this.name,
    required this.units,
    required this.revenue,
  });

  final String name;
  final int units;
  final double revenue;
}

/// Resumen calculado a partir de una lista de ventas. Es Dart puro,
/// por lo que se puede probar sin Firebase.
class SalesStats {
  const SalesStats({
    required this.total,
    required this.yearTotal,
    required this.monthTotal,
    required this.units,
    required this.operations,
    required this.topProducts,
  });

  final double total;
  final double yearTotal;
  final double monthTotal;
  final int units;
  final int operations;

  /// Ordenados por unidades vendidas (y por ingresos en caso de empate).
  final List<ProductStat> topProducts;

  static const empty = SalesStats(
    total: 0,
    yearTotal: 0,
    monthTotal: 0,
    units: 0,
    operations: 0,
    topProducts: [],
  );

  factory SalesStats.from(List<Sale> sales, {DateTime? now}) {
    final today = now ?? DateTime.now();
    var total = 0.0;
    var yearTotal = 0.0;
    var monthTotal = 0.0;
    var units = 0;

    final names = <String, String>{};
    final unitsByProduct = <String, int>{};
    final revenueByProduct = <String, double>{};

    for (final sale in sales) {
      total += sale.total;
      units += sale.quantity;

      final date = sale.createdAt;
      if (date != null && date.year == today.year) {
        yearTotal += sale.total;
        if (date.month == today.month) monthTotal += sale.total;
      }

      // "Playera" y "playera " cuentan como el mismo producto.
      final key = sale.product.trim().toLowerCase();
      names.putIfAbsent(key, () => sale.product.trim());
      unitsByProduct[key] = (unitsByProduct[key] ?? 0) + sale.quantity;
      revenueByProduct[key] = (revenueByProduct[key] ?? 0) + sale.total;
    }

    final top = [
      for (final key in names.keys)
        ProductStat(
          name: names[key]!,
          units: unitsByProduct[key] ?? 0,
          revenue: revenueByProduct[key] ?? 0,
        ),
    ]..sort((a, b) {
        final byUnits = b.units.compareTo(a.units);
        return byUnits != 0 ? byUnits : b.revenue.compareTo(a.revenue);
      });

    return SalesStats(
      total: total,
      yearTotal: yearTotal,
      monthTotal: monthTotal,
      units: units,
      operations: sales.length,
      topProducts: top,
    );
  }
}
