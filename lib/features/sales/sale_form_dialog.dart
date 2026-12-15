import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/sale.dart';
import '../../services/services.dart';
import '../../widgets/dialogs.dart';

/// Abre el formulario y, si se confirma, guarda la venta.
Future<void> addSaleFlow(BuildContext context) async {
  final draft = await showDialog<SaleDraft>(
    context: context,
    builder: (_) => const SaleFormDialog(),
  );
  if (draft == null || !context.mounted) return;
  await runWithFeedback(
    context,
    () => Services.sales.create(
      draft,
      uid: Services.auth.uid,
      sellerName: Services.auth.displayName,
    ),
    success: 'Venta guardada',
  );
}

class SaleFormDialog extends StatefulWidget {
  const SaleFormDialog({super.key});

  @override
  State<SaleFormDialog> createState() => _SaleFormDialogState();
}

class _SaleFormDialogState extends State<SaleFormDialog> {
  final _form = GlobalKey<FormState>();
  final _product = TextEditingController();
  final _client = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _unitPrice = TextEditingController();

  @override
  void dispose() {
    _product.dispose();
    _client.dispose();
    _quantity.dispose();
    _unitPrice.dispose();
    super.dispose();
  }

  double get _total =>
      (int.tryParse(_quantity.text.trim()) ?? 0) *
      (parseMoney(_unitPrice.text) ?? 0);

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      SaleDraft(
        product: _product.text.trim(),
        client: _client.text.trim(),
        quantity: int.parse(_quantity.text.trim()),
        unitPrice: parseMoney(_unitPrice.text) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Registrar venta'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _product,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Producto'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Escribe el producto'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _client,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Cliente (opcional)'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _quantity,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Cantidad'),
                    validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) < 1
                        ? 'Cantidad no válida'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _unitPrice,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Precio por unidad',
                      prefixText: '\$ ',
                    ),
                    validator: (v) {
                      final value = parseMoney(v ?? '');
                      return (value == null || value < 0) ? 'Precio no válido' : null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(color: AppColors.muted)),
                      Text(
                        formatMoney(_total),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(onPressed: _submit, child: const Text('Guardar venta')),
        ],
      );
}
