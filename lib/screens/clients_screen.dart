import 'package:flutter/material.dart';
import '../models/client.dart';
import '../services/client_service.dart';

class ClientsScreen extends StatefulWidget {
  @override
  _ClientsScreenState createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final ClientService _clientService = ClientService();
  List<Client> _clients = [];
  bool _isLoading = true;
  bool _backendConnected = false;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    try {
      _backendConnected = await _clientService.testConnection();
      _clients = await _clientService.getClients();
    } catch (e) {
      print('Error loading clients: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addClient() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Client'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && emailController.text.isNotEmpty) {
                final newClient = Client(
                  name: nameController.text,
                  email: emailController.text,
                );

                try {
                  await _clientService.createClient(newClient);
                  Navigator.pop(context);
                  _loadClients();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Client added successfully!')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteClient(Client client) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Client'),
        content: Text('Are you sure you want to delete ${client.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _clientService.deleteClient(client.id!);
        _loadClients();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${client.name} deleted successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting client: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Status Bar
          Container(
            padding: EdgeInsets.all(12),
            color: _backendConnected ? Colors.green[100] : Colors.orange[100],
            child: Row(
              children: [
                Icon(
                  _backendConnected ? Icons.cloud_done : Icons.cloud_off,
                  color: _backendConnected ? Colors.green : Colors.orange,
                ),
                SizedBox(width: 8),
                Text(_backendConnected ? 'Connected' : 'Offline'),
                Spacer(),
                IconButton(
                  icon: Icon(Icons.refresh),
                  onPressed: _loadClients,
                ),
              ],
            ),
          ),

          // Clients List
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _clients.isEmpty
                    ? Center(child: Text('No clients found'))
                    : ListView.builder(
                        itemCount: _clients.length,
                        itemBuilder: (context, index) {
                          final client = _clients[index];
                          return Card(
                            margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(child: Text(client.name[0])),
                              title: Text(client.name),
                              subtitle: Text(client.email),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteClient(client),
                                  ),
                                  Icon(Icons.arrow_forward),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addClient,
        child: Icon(Icons.add),
      ),
    );
  }
}
