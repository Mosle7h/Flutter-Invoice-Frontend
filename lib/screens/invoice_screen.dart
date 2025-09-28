import 'package:flutter/material.dart';
import 'package:invoice_frontend/models/invoice_item.dart';
import 'package:invoice_frontend/models/invoice_status.dart';
import '../models/invoice.dart';
import '../models/client.dart';
import '../services/invoice_service.dart';
import '../services/client_service.dart';
import 'create_invoice_screen.dart';

class InvoicesScreen extends StatefulWidget {
  @override
  _InvoicesScreenState createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final InvoiceService _invoiceService = InvoiceService();
  final ClientService _clientService = ClientService();
  List<Invoice> _invoices = [];
  List<Client> _clients = [];
  bool _isLoading = true;
  bool _backendConnected = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
  try {
    _backendConnected = await _invoiceService.testConnection();
    final invoices = await _invoiceService.getInvoices();
    final clients = await _clientService.getClients();

    // Assign the full client object to each invoice
    final invoicesWithClients = invoices.map((inv) {
      final client = clients.firstWhere(
        (c) => c.id == inv.clientId,
        orElse: () => Client(id: inv.clientId, name: 'Unknown Client', email: ''),
      );
      return inv.copyWith(client: client);
    }).toList();

    setState(() {
      _invoices = invoicesWithClients;
      _clients = clients;
    });
  } catch (e) {
    print('Error loading data: $e');
    setState(() {
      _invoices = _getFallbackInvoices();
      _clients = _getFallbackClients();
    });
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}


  Future<void> _deleteInvoice(Invoice invoice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: Text('Are you sure you want to delete ${invoice.invoiceNumber}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _invoiceService.deleteInvoice(invoice.id!);
      if (success) {
        setState(() => _invoices.removeWhere((i) => i.id == invoice.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${invoice.invoiceNumber} deleted')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete invoice')),
        );
      }
    }
  }

  Future<void> _updateInvoiceStatus(Invoice invoice, InvoiceStatus newStatus) async {
    final updated = invoice.copyWith(status: newStatus);
    final success = await _invoiceService.updateInvoice(updated);
    if (success) {
      setState(() {
        final index = _invoices.indexWhere((i) => i.id == invoice.id);
        if (index != -1) _invoices[index] = updated;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to ${newStatus.label}')),
      );
    }
  }

  List<Invoice> _getFallbackInvoices() {
    return [
      Invoice(
        id: 1,
        invoiceNumber: 'INV-001',
        clientId: 1,
        issueDate: DateTime.now().subtract(const Duration(days: 10)),
        dueDate: DateTime.now().add(const Duration(days: 20)),
        items: [
          InvoiceItem(description: 'Website Development', quantity: 10, unitPrice: 50.0),
        ],
        taxRate: 10.0,
        status: InvoiceStatus.paid,
      ),
    ];
  }

  List<Client> _getFallbackClients() {
    return [
      Client(id: 1, name: 'John Doe', email: 'john@example.com'),
      Client(id: 2, name: 'Jane Smith', email: 'jane@example.com'),
    ];
  }

  void _navigateToCreateInvoice() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateInvoiceScreen(clients: _clients)),
    ).then((_) => _loadData());
  }

  void _viewInvoiceDetails(Invoice invoice) {
    final client = _clients.firstWhere(
      (c) => c.id == invoice.clientId,
      orElse: () => Client(name: 'Unknown Client', email: ''),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InvoiceDetailsScreen(
          invoice: invoice,
          client: client,
          onDelete: () => _deleteInvoice(invoice),
          onStatusChange: (newStatus) => _updateInvoiceStatus(invoice, newStatus),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60, maxHeight: 80),
            child: Container(
              padding: const EdgeInsets.all(12),
              color: _backendConnected ? Colors.green[100] : Colors.orange[100],
              child: Row(
                children: [
                  Icon(_backendConnected ? Icons.cloud_done : Icons.cloud_off,
                      color: _backendConnected ? Colors.green : Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _backendConnected ? 'Connected to Backend' : 'Working Offline',
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.refresh, size: 20), onPressed: _loadData),
                ],
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _invoices.isEmpty
                    ? _buildEmptyView()
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          itemCount: _invoices.length,
                          itemBuilder: (context, index) {
                            final invoice = _invoices[index];
                            final client = _clients.firstWhere(
                              (c) => c.id == invoice.clientId,
                              orElse: () => Client(name: 'Unknown Client', email: ''),
                            );

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: invoice.status.color.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(Icons.receipt, color: invoice.status.color, size: 20),
                                ),
                                title: Text(invoice.invoiceNumber,
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(client.name),
                                    Text('Due: ${_formatDate(invoice.dueDate)}'),
                                    Text('Status: ${invoice.status.label}',
                                        style: TextStyle(color: invoice.status.color)),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteInvoice(invoice),
                                ),
                                onTap: () => _viewInvoiceDetails(invoice),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreateInvoice,
        child: const Icon(Icons.add),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No Invoices', style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text('Create your first invoice to get started',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _navigateToCreateInvoice, child: const Text('Create Invoice')),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}

/// New full-screen details page instead of dialog
class InvoiceDetailsScreen extends StatelessWidget {
  final Invoice invoice;
  final Client client;
  final VoidCallback onDelete;
  final Function(InvoiceStatus) onStatusChange;

  const InvoiceDetailsScreen({
    required this.invoice,
    required this.client,
    required this.onDelete,
    required this.onStatusChange,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    InvoiceStatus _selectedStatus = invoice.status;

    return Scaffold(
      appBar: AppBar(
        title: Text(invoice.invoiceNumber),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              onDelete();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Client: ${client.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Issue Date: ${invoice.issueDate.day}/${invoice.issueDate.month}/${invoice.issueDate.year}'),
            Text('Due Date: ${invoice.dueDate.day}/${invoice.dueDate.month}/${invoice.dueDate.year}'),
            const SizedBox(height: 12),
            const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...invoice.items.map((item) => Text(
                '• ${item.description} - ${item.quantity} x \$${item.unitPrice} = \$${item.totalAmount}')),
            const SizedBox(height: 12),
            Text('Subtotal: \$${invoice.subtotal.toStringAsFixed(2)}'),
            Text('Tax (${invoice.taxRate}%): \$${(invoice.subtotal * invoice.taxRate / 100).toStringAsFixed(2)}'),
            Text('Total: \$${invoice.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<InvoiceStatus>(
              value: _selectedStatus,
              items: InvoiceStatus.values.map((status) {
                return DropdownMenuItem(value: status, child: Text(status.label));
              }).toList(),
              onChanged: (status) {
                if (status != null) onStatusChange(status);
              },
            ),
          ],
        ),
      ),
    );
  }
}
