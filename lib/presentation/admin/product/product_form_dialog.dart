import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:inventory_app/model/price.dart';
import 'package:inventory_app/model/product_model.dart';

/// Creates or edits a product. Pops the filled product, or null on cancel.
class ProductFormDialog extends StatefulWidget {
  final ProductModel? product;

  const ProductFormDialog({super.key, this.product});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(
    text: widget.product == null ? '' : formatPrice(widget.product!.price),
  );
  late final _quantity = TextEditingController(
    text: widget.product?.quantity.toString(),
  );

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _quantity.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ProductModel(
        id: widget.product?.id,
        name: _name.text.trim(),
        price: parsePrice(_price.text)!,
        quantity: int.parse(_quantity.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.product == null ? 'Agregar producto' : 'Editar producto',
      ),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                TextFormField(
                  controller: _name,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Producto'),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Escribe el nombre.'
                      : null,
                ),
                TextFormField(
                  controller: _price,
                  decoration: const InputDecoration(
                    labelText: 'Precio',
                    prefixText: r'$ ',
                  ),
                  validator: (value) => parsePrice(value ?? '') == null
                      ? 'Escribe un precio válido, como 45.000 o 1.250,50.'
                      : null,
                ),
                TextFormField(
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: const InputDecoration(labelText: 'Cantidad'),
                  validator: (value) =>
                      (value ?? '').isEmpty ? 'Escribe la cantidad.' : null,
                  onFieldSubmitted: (_) => _save(),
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
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
