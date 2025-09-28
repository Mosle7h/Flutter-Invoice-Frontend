import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:invoice_frontend/models/invoice_status.dart';
import '../models/invoice.dart';
import '../models/invoice_item.dart';

class InvoiceService {
  // Try multiple URLs with fallback
  static const List<String> baseUrls = [
    "http://192.168.0.106:8081",
    "http://10.0.2.2:8081",
    "http://localhost:8081",
    "http://127.0.0.1:8081",
  ];

  Future<List<Invoice>> getInvoices() async {
    print('🔍 Attempting to fetch invoices from backend...');
    
    for (final baseUrl in baseUrls) {
      try {
        print('Trying: $baseUrl/api/invoices');
        
        final response = await http
            .get(Uri.parse('$baseUrl/api/invoices'))
            .timeout(const Duration(seconds: 3));

        if (response.statusCode == 200) {
          final List<dynamic> data = json.decode(response.body);
          print('✅ Successfully loaded ${data.length} invoices');
          return data.map((json) => Invoice.fromMap(json)).toList();
        }
      } catch (e) {
        print('❌ Failed to connect to $baseUrl: $e');
        continue;
      }
    }

    // Mock data if backend not available
    print('⚠️ Using mock invoice data');
    return _getMockInvoices();
  }

  Future<Invoice> createInvoice(Invoice invoice) async {
    for (final baseUrl in baseUrls) {
      try {
        final response = await http
            .post(
              Uri.parse('$baseUrl/api/invoices'),
              headers: {"Content-Type": "application/json"},
              body: json.encode(invoice.toMap()),
            )
            .timeout(const Duration(seconds: 3));

        if (response.statusCode == 200 || response.statusCode == 201) {
          return Invoice.fromMap(json.decode(response.body));
        }
      } catch (e) {
        continue;
      }
    }

    // Return mock invoice if backend not available
    return invoice.copyWith(id: DateTime.now().millisecondsSinceEpoch);
  }

  Future<bool> updateInvoice(Invoice invoice) async {
    for (final baseUrl in baseUrls) {
      try {
        final response = await http
            .put(
              Uri.parse('$baseUrl/api/invoices/${invoice.id}'),
              headers: {"Content-Type": "application/json"},
              body: json.encode(invoice.toMap()),
            )
            .timeout(const Duration(seconds: 3));

        if (response.statusCode == 200) {
          print('✅ Invoice ${invoice.id} updated successfully');
          return true;
        }
      } catch (e) {
        print('❌ Failed to update invoice at $baseUrl: $e');
        continue;
      }
    }

    print('⚠️ Backend not available, simulating update for invoice ${invoice.id}');
    return true; // Simulate success in offline mode
  }

  Future<bool> deleteInvoice(int id) async {
    for (final baseUrl in baseUrls) {
      try {
        final response = await http
            .delete(Uri.parse('$baseUrl/api/invoices/$id'))
            .timeout(const Duration(seconds: 3));

        if (response.statusCode == 200 || response.statusCode == 204) {
          print('🗑️ Invoice $id deleted successfully from backend');
          return true;
        }
      } catch (e) {
        print('❌ Failed to delete from $baseUrl: $e');
        continue;
      }
    }

    print('⚠️ Backend not available, simulating delete for invoice $id');
    return true; // Mock delete always succeeds
  }

  Future<bool> testConnection() async {
    for (final baseUrl in baseUrls) {
      try {
        final response = await http
            .get(Uri.parse('$baseUrl/api/health'))
            .timeout(const Duration(seconds: 2));
        return response.statusCode == 200;
      } catch (e) {
        continue;
      }
    }
    return false;
  }

  // Mock data for development
  List<Invoice> _getMockInvoices() {
    return [
      Invoice(
        id: 1,
        invoiceNumber: 'INV-001',
        clientId: 1,
        issueDate: DateTime.now().subtract(const Duration(days: 10)),
        dueDate: DateTime.now().add(const Duration(days: 20)),
        items: [
          InvoiceItem(description: 'Website Development', quantity: 10, unitPrice: 50.0),
          InvoiceItem(description: 'SEO Optimization', quantity: 5, unitPrice: 30.0),
        ],
        taxRate: 10.0,
        status: InvoiceStatus.paid,
      ),
      Invoice(
        id: 2,
        invoiceNumber: 'INV-002',
        clientId: 2,
        issueDate: DateTime.now().subtract(const Duration(days: 5)),
        dueDate: DateTime.now().add(const Duration(days: 25)),
        items: [
          InvoiceItem(description: 'Mobile App Development', quantity: 20, unitPrice: 75.0),
        ],
        taxRate: 15.0,
        status: InvoiceStatus.sent,
      ),
    ];
  }
}
