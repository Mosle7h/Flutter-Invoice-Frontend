import 'package:flutter/material.dart';
import 'package:invoice_frontend/models/invoice_status.dart';
import '../models/invoice.dart';
import '../models/invoice_item.dart';
import '../models/client.dart';
import '../services/invoice_service.dart';

class CreateInvoiceScreen extends StatefulWidget {
  final List<Client> clients;

  const CreateInvoiceScreen({required this.clients});

  @override
  _CreateInvoiceScreenState createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final InvoiceService _invoiceService = InvoiceService();
  final _formKey = GlobalKey<FormState>();

  Client? _selectedClient;
  DateTime _dueDate = DateTime.now().add(Duration(days: 30));
  final List<InvoiceItem> _items = [];
  final TextEditingController _notesController = TextEditingController();
  double _taxRate = 0.0;

  // Invoice status (new)
  InvoiceStatus _selectedStatus = InvoiceStatus.draft;

  // Item form controllers
  final TextEditingController _itemDescriptionController = TextEditingController();
  final TextEditingController _itemQuantityController = TextEditingController(text: '1');
  final TextEditingController _itemPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.clients.isNotEmpty) {
      _selectedClient = widget.clients.first;
    }
  }

  void _addItem() {
    final description = _itemDescriptionController.text.trim();
    final quantity = int.tryParse(_itemQuantityController.text) ?? 1;
    final price = double.tryParse(_itemPriceController.text) ?? 0.0;

    if (description.isEmpty) {
      _showSnackbar('Please enter item description');
      return;
    }

    if (price <= 0) {
      _showSnackbar('Please enter a valid price');
      return;
    }

    setState(() {
      _items.add(InvoiceItem(
        description: description,
        quantity: quantity,
        unitPrice: price,
      ));
      _clearItemFields();
    });

    _showSnackbar('Item added successfully');
  }

  void _clearItemFields() {
    _itemDescriptionController.clear();
    _itemQuantityController.text = '1';
    _itemPriceController.clear();
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
    _showSnackbar('Item removed');
  }

  Future<void> _createInvoice() async {
    if (_selectedClient == null) {
      _showSnackbar('Please select a client');
      return;
    }

    if (_items.isEmpty) {
      _showSnackbar('Please add at least one item');
      return;
    }

    final invoice = Invoice(
      invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch}',
      clientId: _selectedClient!.id!,
      issueDate: DateTime.now(),
      dueDate: _dueDate,
      items: _items,
      taxRate: _taxRate,
      notes: _notesController.text.trim(),
      status: _selectedStatus, // ✅ use chosen status
    );

    try {
      await _invoiceService.createInvoice(invoice);
      _showSnackbar('Invoice created successfully!', isError: false);
      Navigator.pop(context);
    } catch (e) {
      _showSnackbar('Error creating invoice: $e');
    }
  }

  void _showSnackbar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  double get _subtotal => _items.fold(0.0, (sum, item) => sum + item.totalAmount);
  double get _totalAmount => _subtotal + (_subtotal * _taxRate / 100);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Invoice'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Client Selection
              DropdownButtonFormField<Client>(
                value: _selectedClient,
                decoration: InputDecoration(
                  labelText: 'Client',
                  border: OutlineInputBorder(),
                ),
                items: widget.clients.map((client) {
                  return DropdownMenuItem<Client>(
                    value: client,
                    child: Text(client.name),
                  );
                }).toList(),
                onChanged: (client) => setState(() => _selectedClient = client),
                validator: (value) => value == null ? 'Please select a client' : null,
              ),
              SizedBox(height: 16),

              // ✅ Status Selection
              DropdownButtonFormField<InvoiceStatus>(
                value: _selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: InvoiceStatus.values.map((status) {
                  return DropdownMenuItem<InvoiceStatus>(
                    value: status,
                    child: Text(status.label),
                  );
                }).toList(),
                onChanged: (status) => setState(() => _selectedStatus = status!),
              ),
              SizedBox(height: 16),

              // Due Date
              InkWell(
                onTap: _selectDueDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Due Date',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${_dueDate.day}/${_dueDate.month}/${_dueDate.year}'),
                      Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Tax Rate
              TextFormField(
                initialValue: _taxRate.toString(),
                decoration: InputDecoration(
                  labelText: 'Tax Rate (%)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => _taxRate = double.tryParse(value) ?? 0.0),
              ),
              SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Notes (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 24),

              // Add Items Section
              Text('Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _itemDescriptionController,
                        decoration: InputDecoration(
                          labelText: 'Item Description',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _itemQuantityController,
                              decoration: InputDecoration(
                                labelText: 'Quantity',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _itemPriceController,
                              decoration: InputDecoration(
                                labelText: 'Unit Price',
                                border: OutlineInputBorder(),
                                prefixText: '\$ ',
                              ),
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _addItem,
                        child: Text('Add Item'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Items List
              if (_items.isNotEmpty) ...[
                Text('Added Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                ..._items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Card(
                    child: ListTile(
                      title: Text(item.description),
                      subtitle: Text('${item.quantity} x \$${item.unitPrice.toStringAsFixed(2)}'),
                      trailing: Text('\$${item.totalAmount.toStringAsFixed(2)}'),
                      leading: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeItem(index),
                      ),
                    ),
                  );
                }),
                SizedBox(height: 16),
              ],

              // Summary
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildSummaryRow('Subtotal:', _subtotal),
                      _buildSummaryRow('Tax (${_taxRate}%):', _subtotal * _taxRate / 100),
                      Divider(),
                      _buildSummaryRow('Total:', _totalAmount, isBold: true),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Create Invoice Button
              ElevatedButton(
                onPressed: _createInvoice,
                child: Text(
                  'Create Invoice',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    _itemDescriptionController.dispose();
    _itemQuantityController.dispose();
    _itemPriceController.dispose();
    super.dispose();
  }
}
