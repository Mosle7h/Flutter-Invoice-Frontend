import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import '../models/client.dart';

class ClientService {
  // List of backend URLs to try
  static const List<String> baseUrls = [
    "http://192.168.0.106:8081", // LAN IP
    "http://10.0.2.2:8081",      // Android emulator
    "http://localhost:8081",     // Localhost
    "http://127.0.0.1:8081",     // Localhost loopback
  ];

  // =======================
  // HTTP Client version
  // =======================
  Future<List<Client>> getClients() async {
    print('🔍 Attempting to connect to backend...');
    for (final baseUrl in baseUrls) {
      try {
        print('Trying: $baseUrl/api/clients');

        final response = await http.get(
          Uri.parse('$baseUrl/api/clients'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200 && response.body.isNotEmpty) {
          final List<dynamic> data = json.decode(response.body);
          print('✅ Loaded ${data.length} clients from $baseUrl');
          return data.map((json) => Client.fromMap(json)).toList();
        } else {
          print('❌ Server returned ${response.statusCode} at $baseUrl');
        }
      } catch (e) {
        print('❌ Failed to connect to $baseUrl: $e');
      }
    }

    print('⚠️ Backend unavailable. Using mock data.');
    return _getMockClients();
  }

  Future<void> createClient(Client client) async {
    for (final baseUrl in baseUrls) {
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/api/clients'),
          headers: {"Content-Type": "application/json"},
          body: json.encode(client.toMap()),
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200 || response.statusCode == 201) {
          print('✅ Client created at $baseUrl');
          return;
        } else {
          print('❌ Failed to create client: ${response.statusCode}');
        }
      } catch (e) {
        print('❌ Error creating client at $baseUrl: $e');
      }
    }
    print('⚠️ Could not create client. Backend not reachable.');
  }

  Future<void> deleteClient(int id) async {
    for (final baseUrl in baseUrls) {
      try {
        final response = await http.delete(
          Uri.parse('$baseUrl/api/clients/$id'),
          headers: {"Content-Type": "application/json"},
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200 || response.statusCode == 204) {
          print('✅ Client deleted at $baseUrl');
          return;
        } else {
          print('❌ Failed to delete client: ${response.statusCode}');
        }
      } catch (e) {
        print('❌ Error deleting client at $baseUrl: $e');
      }
    }
    print('⚠️ Could not delete client. Backend not reachable.');
  }

  Future<bool> testConnection() async {
    for (final baseUrl in baseUrls) {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/api/health'),
        ).timeout(const Duration(seconds: 2));

        if (response.statusCode == 200) {
          print('✅ Backend connection successful: $baseUrl');
          return true;
        }
      } catch (e) {
        print('❌ Backend connection failed: $baseUrl');
      }
    }
    print('⚠️ No backend connection available');
    return false;
  }

  // =======================
  // Dio version
  // =======================
  Future<List<Client>> getClientsWithDio() async {
    final dio = Dio();

    for (final baseUrl in baseUrls) {
      try {
        final response = await dio.get('$baseUrl/api/clients');
        if (response.statusCode == 200 && response.data != null) {
          final List<dynamic> data = response.data;
          return data.map((json) => Client.fromMap(json)).toList();
        }
      } catch (e) {
        print('❌ Dio error at $baseUrl: $e');
      }
    }

    print('⚠️ Backend unavailable (Dio). Using mock data.');
    return _getMockClients();
  }

  // =======================
  // Mock data fallback
  // =======================
  List<Client> _getMockClients() {
    return [
      Client(id: 1, name: 'John Doe', email: 'john@example.com', phone: '123-456-7890'),
      Client(id: 2, name: 'Jane Smith', email: 'jane@example.com', phone: '123-456-7891'),
      Client(id: 3, name: 'Acme Corporation', email: 'contact@acme.com', phone: '123-456-7892'),
      Client(id: 4, name: 'Tech Solutions Ltd', email: 'info@techsolutions.com', phone: '123-456-7893'),
    ];
  }
}
