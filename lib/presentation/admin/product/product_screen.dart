import 'package:flutter/material.dart';
import 'package:inventory_app/model/price.dart';
import 'package:inventory_app/model/product_model.dart';
import 'package:inventory_app/presentation/admin/product/product_form_dialog.dart';
import 'package:inventory_app/repository/product_repository.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<ProductModel>? _products;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final products = await ProductRepository.getAll();
      if (!mounted) return;
      setState(() {
        _products = products;
        _failed = false;
      });
    } catch (e) {
      debugPrint('Could not load products: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Runs a database change and refreshes the table.
  Future<void> _change(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Could not change products: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el cambio.')),
      );
    }
    await _load();
  }

  Future<void> _openForm([ProductModel? product]) async {
    final result = await showDialog<ProductModel>(
      context: context,
      builder: (context) => ProductFormDialog(product: product),
    );
    if (result == null) return;

    await _change(
      () => result.id == null
          ? ProductRepository.insert(result)
          : ProductRepository.update(result),
    );
  }

  Future<void> _confirmDelete(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Eliminar "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _change(() => ProductRepository.delete(product.id!));
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Center(child: Text('No se pudo cargar el inventario.'));
    }
    final products = _products;
    if (products == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            spacing: 16,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: _openForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar producto'),
                ),
              ),
              if (products.isEmpty)
                const Center(child: Text('Todavía no hay productos.'))
              else
                _buildTable(products),
            ],
          ),
        ),
      ),
    );
  }

  /// Fills the available width and scrolls sideways on narrow screens.
  Widget _buildTable(List<ProductModel> products) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Producto')),
                DataColumn(label: Text('Precio'), numeric: true),
                DataColumn(label: Text('Cantidad'), numeric: true),
                DataColumn(label: Text('Acciones')),
              ],
              rows: [
                for (final product in products)
                  DataRow(
                    cells: [
                      DataCell(Text(product.name)),
                      DataCell(Text('\$ ${formatPrice(product.price)}')),
                      DataCell(Text('${product.quantity}')),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Editar',
                              onPressed: () => _openForm(product),
                              icon: const Icon(Icons.edit),
                            ),
                            IconButton(
                              tooltip: 'Eliminar',
                              onPressed: () => _confirmDelete(product),
                              icon: const Icon(Icons.delete),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
