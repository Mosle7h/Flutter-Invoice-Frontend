class InvoiceItem {
  final int? id;
  final String description;
  final int quantity;
  final double unitPrice;

  InvoiceItem({
    this.id,
    required this.description,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalAmount => quantity * unitPrice;

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id']?.toInt(),
      description: map['description'] ?? '',
      quantity: map['quantity']?.toInt() ?? 1,
      unitPrice: (map['unitPrice'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }
}