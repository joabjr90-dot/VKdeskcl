import 'package:flutter_test/flutter_test.dart';
import 'package:vk_desk/core/format.dart';
import 'package:vk_desk/models/order_status.dart';
import 'package:vk_desk/models/sale.dart';
import 'package:vk_desk/models/sales_stats.dart';

Sale sale(String product, int qty, double unit, DateTime? date) => Sale(
      id: product + qty.toString(),
      product: product,
      client: '',
      quantity: qty,
      unitPrice: unit,
      total: qty * unit,
      sellerName: 'Test',
      createdAt: date,
    );

void main() {
  group('formatMoney', () {
    test('agrega separador de miles y dos decimales', () {
      expect(formatMoney(0), '\$0.00');
      expect(formatMoney(1234.5), '\$1,234.50');
      expect(formatMoney(1234567.891), '\$1,234,567.89');
    });

    test('maneja negativos', () {
      expect(formatMoney(-50), '-\$50.00');
    });
  });

  group('parseMoney', () {
    test('acepta punto y coma decimal', () {
      expect(parseMoney('12.5'), 12.5);
      expect(parseMoney('12,5'), 12.5);
    });

    test('acepta miles con decimales', () {
      expect(parseMoney('1,250.50'), 1250.5);
      expect(parseMoney('\$ 99'), 99);
    });

    test('rechaza texto inválido', () {
      expect(parseMoney(''), isNull);
      expect(parseMoney('abc'), isNull);
    });
  });

  group('OrderStatus', () {
    test('conserva las etiquetas guardadas en Firestore', () {
      expect(OrderStatus.unassigned.label, 'Sin diseñador');
      expect(OrderStatus.designing.label, 'En diseño');
      expect(OrderStatus.designed.label, 'Diseño terminado');
      expect(OrderStatus.delivered.label, 'Entregado');
    });

    test('fromLabel usa "Sin diseñador" si el valor es desconocido', () {
      expect(OrderStatus.fromLabel('Entregado'), OrderStatus.delivered);
      expect(OrderStatus.fromLabel('otro'), OrderStatus.unassigned);
      expect(OrderStatus.fromLabel(null), OrderStatus.unassigned);
    });
  });

  group('SalesStats', () {
    final now = DateTime(2026, 12, 14);

    test('lista vacía da ceros', () {
      final stats = SalesStats.from(const [], now: now);
      expect(stats.total, 0);
      expect(stats.operations, 0);
      expect(stats.topProducts, isEmpty);
    });

    test('suma totales por año y por mes', () {
      final stats = SalesStats.from([
        sale('Taza', 2, 100, DateTime(2026, 12, 1)),
        sale('Taza', 1, 100, DateTime(2026, 3, 1)),
        sale('Gorra', 1, 300, DateTime(2025, 12, 1)),
      ], now: now);

      expect(stats.total, 600);
      expect(stats.yearTotal, 300);
      expect(stats.monthTotal, 200);
      expect(stats.units, 4);
      expect(stats.operations, 3);
    });

    test('agrupa productos sin importar mayúsculas y ordena por unidades', () {
      final stats = SalesStats.from([
        sale('Gorra', 1, 300, DateTime(2026, 12, 1)),
        sale('Taza', 2, 100, DateTime(2026, 12, 2)),
        sale('taza ', 3, 100, DateTime(2026, 12, 3)),
      ], now: now);

      expect(stats.topProducts.length, 2);
      expect(stats.topProducts.first.name, 'Taza');
      expect(stats.topProducts.first.units, 5);
      expect(stats.topProducts.first.revenue, 500);
      expect(stats.topProducts.last.name, 'Gorra');
    });

    test('ventas sin fecha cuentan en el total pero no en año/mes', () {
      final stats = SalesStats.from([sale('Taza', 1, 100, null)], now: now);
      expect(stats.total, 100);
      expect(stats.yearTotal, 0);
      expect(stats.monthTotal, 0);
    });
  });
}
