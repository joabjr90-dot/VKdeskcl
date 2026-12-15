import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../models/order.dart';
import '../../services/services.dart';
import '../../widgets/dialogs.dart';

/// Abre el formulario y, si se confirma, guarda el pedido.
Future<void> addOrderFlow(BuildContext context) async {
  final draft = await showDialog<OrderDraft>(
    context: context,
    builder: (_) => const OrderFormDialog(),
  );
  if (draft == null || !context.mounted) return;
  await runWithFeedback(
    context,
    () => Services.orders.create(draft, createdBy: Services.auth.uid),
    success: 'Pedido registrado',
  );
}

class OrderFormDialog extends StatefulWidget {
  const OrderFormDialog({super.key});

  @override
  State<OrderFormDialog> createState() => _OrderFormDialogState();
}

class _OrderFormDialogState extends State<OrderFormDialog> {
  final _form = GlobalKey<FormState>();
  final _client = TextEditingController();
  final _phone = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController(text: '0');

  @override
  void dispose() {
    _client.dispose();
    _phone.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  String? _required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      OrderDraft(
        client: _client.text.trim(),
        phone: _phone.text.trim(),
        description: _description.text.trim(),
        price: parseMoney(_price.text) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Registrar pedido'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _client,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nombre del cliente'),
                    validator: (v) => _required(v, 'Escribe el cliente'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Teléfono (opcional)'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _description,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Descripción del trabajo'),
                    validator: (v) => _required(v, 'Describe el pedido'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio acordado',
                      prefixText: '\$ ',
                    ),
                    validator: (v) {
                      final value = parseMoney(v ?? '');
                      return (value == null || value < 0) ? 'Precio no válido' : null;
                    },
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
          FilledButton(onPressed: _submit, child: const Text('Guardar pedido')),
        ],
      );
}
