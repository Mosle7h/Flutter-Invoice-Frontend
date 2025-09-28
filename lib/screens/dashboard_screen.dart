import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            
            // Stats Cards
            Row(
              children: [
                _buildStatCard('Total Clients', '12', Icons.people, Colors.blue),
                SizedBox(width: 10),
                _buildStatCard('Total Invoices', '8', Icons.receipt, Colors.green),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                _buildStatCard('Pending', '3', Icons.pending, Colors.orange),
                SizedBox(width: 10),
                _buildStatCard('Revenue', '\$2,450', Icons.attach_money, Colors.purple),
              ],
            ),
            
            SizedBox(height: 30),
            Text(
              'Recent Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            
            Expanded(
              child: ListView(
                children: [
                  _buildActivityItem('New invoice created', 'INV-008 for John Doe', Icons.receipt),
                  _buildActivityItem('Client added', 'Sarah Johnson', Icons.person_add),
                  _buildActivityItem('Payment received', '\$500 from Jane Smith', Icons.payment),
                  _buildActivityItem('Invoice overdue', 'INV-005 for Acme Corp', Icons.warning),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              SizedBox(height: 8),
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(title, style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle, IconData icon) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Text('2h ago', style: TextStyle(color: Colors.grey)),
      ),
    );
  }
}