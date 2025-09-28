import 'package:invoice_frontend/models/invoice_item.dart';
import 'package:invoice_frontend/models/invoice_status.dart';
import 'package:invoice_frontend/models/client.dart';

class Invoice {
  final int? id;
  final String invoiceNumber;
  final int clientId;
  final Client? client; // <-- store full client object
  final DateTime issueDate;
  final DateTime dueDate;
  final List<InvoiceItem> items;
  final double taxRate;
  final String? notes;
  final InvoiceStatus status;

  Invoice({
    this.id,
    required this.invoiceNumber,
    required this.clientId,
    this.client,
    required this.issueDate,
    required this.dueDate,
    required this.items,
    this.taxRate = 0.0,
    this.notes,
    this.status = InvoiceStatus.draft,
  });

  // copyWith method to allow updates like changing status
  Invoice copyWith({
    int? id,
    String? invoiceNumber,
    int? clientId,
    Client? client,
    DateTime? issueDate,
    DateTime? dueDate,
    List<InvoiceItem>? items,
    double? taxRate,
    String? notes,
    InvoiceStatus? status,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      clientId: clientId ?? this.clientId,
      client: client ?? this.client,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      items: items ?? this.items,
      taxRate: taxRate ?? this.taxRate,
      notes: notes ?? this.notes,
      status: status ?? this.status,
    );
  }

  factory Invoice.fromMap(Map<String, dynamic> map) {
    final clientMap = map['client'];
    return Invoice(
      id: map['id']?.toInt(),
      clientId: clientMap != null ? clientMap['id']?.toInt() ?? 0 : map['clientId']?.toInt() ?? 0,
      client: clientMap != null ? Client.fromMap(clientMap) : null,
      invoiceNumber: map['invoiceNumber'] ?? '',
      issueDate: DateTime.parse(map['issueDate']),
      dueDate: DateTime.parse(map['dueDate']),
      items: map['items'] != null
          ? (map['items'] as List).map((item) => InvoiceItem.fromMap(item)).toList()
          : [],
      taxRate: (map['taxRate'] ?? 0.0).toDouble(),
      notes: map['notes'],
      status: InvoiceStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == (map['status'] ?? 'draft').toString().toLowerCase(),
        orElse: () => InvoiceStatus.draft,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'client': {'id': clientId}, // Backend only needs ID
      'issueDate': issueDate.toIso8601String().split('T')[0],
      'dueDate': dueDate.toIso8601String().split('T')[0],
      'items': items.map((item) => item.toMap()).toList(),
      'taxRate': taxRate,
      'notes': notes,
      'status': status.name.toUpperCase(),
    };
  }

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalAmount);

  double get totalAmount => subtotal + (subtotal * taxRate / 100);
}
