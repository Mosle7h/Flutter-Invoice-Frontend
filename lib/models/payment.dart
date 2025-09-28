class Payment {
  final int? id;
  final double amount;
  final String paymentMethod;
  final String? transactionId;
  final String? notes;
  final String paymentDate;

  Payment({
    this.id,
    required this.amount,
    required this.paymentMethod,
    this.transactionId,
    this.notes,
    required this.paymentDate,
  });

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      amount: map['amount'],
      paymentMethod: map['paymentMethod'],
      transactionId: map['transactionId'],
      notes: map['notes'],
      paymentDate: map['paymentDate'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'notes': notes,
      'paymentDate': paymentDate,
    };
  }
}
