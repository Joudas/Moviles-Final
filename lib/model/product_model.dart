class ProductModel {
  final int? id;
  final String name;
  final double price;
  final int quantity;

  const ProductModel({
    this.id,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory ProductModel.fromMap(Map<String, Object?> map) => ProductModel(
    id: map['id'] as int,
    name: map['name'] as String,
    price: (map['price'] as num).toDouble(),
    quantity: map['quantity'] as int,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'price': price,
    'quantity': quantity,
  };
}
