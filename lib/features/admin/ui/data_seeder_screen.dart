import 'package:beez_dms/core/services/data_seeder.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:flutter/material.dart';

/// Admin screen to seed test data into Firestore
/// This provides a UI to quickly populate the database without Firebase Console
class DataSeederScreen extends StatefulWidget {
  const DataSeederScreen({super.key});

  @override
  State<DataSeederScreen> createState() => _DataSeederScreenState();
}

class _DataSeederScreenState extends State<DataSeederScreen> {
  bool _isSeeding = false;
  String _statusMessage = 'Ready to seed data';
  Color _statusColor = Colors.grey;

  Future<void> _seedAllData() async {
    setState(() {
      _isSeeding = true;
      _statusMessage = 'Seeding data...';
      _statusColor = Colors.orange;
    });

    try {
      // Use the global Firestore instance from main.dart
      final seeder = DataSeeder(fireStore!);
      
      await seeder.seedAllData();
      
      setState(() {
        _statusMessage = '✅ All data seeded successfully!';
        _statusColor = Colors.green;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() => _isSeeding = false);
    }
  }

  Future<void> _seedUsers() async {
    setState(() => _isSeeding = true);
    try {
      final seeder = DataSeeder(fireStore!);
      await seeder.seedUsers();
      setState(() {
        _statusMessage = '✅ Users seeded successfully!';
        _statusColor = Colors.green;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() => _isSeeding = false);
    }
  }

  Future<void> _seedProducts() async {
    setState(() => _isSeeding = true);
    try {
      final seeder = DataSeeder(fireStore!);
      await seeder.seedProducts();
      setState(() {
        _statusMessage = '✅ Products seeded successfully!';
        _statusColor = Colors.green;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() => _isSeeding = false);
    }
  }

  Future<void> _seedCustomers() async {
    setState(() => _isSeeding = true);
    try {
      final seeder = DataSeeder(fireStore!);
      await seeder.seedCustomers();
      setState(() {
        _statusMessage = '✅ Customers seeded successfully!';
        _statusColor = Colors.green;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() => _isSeeding = false);
    }
  }

  Future<void> _clearAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Warning'),
        content: const Text(
          'This will DELETE all products and customers from the database. '
          'This action cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSeeding = true);
    try {
      final seeder = DataSeeder(fireStore!);
      await seeder.clearAllData();
      setState(() {
        _statusMessage = '✅ All data cleared!';
        _statusColor = Colors.orange;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() => _isSeeding = false);
    }
  }

  Future<void> _clearProducts() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Clear Products'),
        content: const Text(
          'This will DELETE all products from the database. '
          'You can re-seed them afterward. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Clear Products'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSeeding = true);
    try {
      final seeder = DataSeeder(fireStore!);
      await seeder.clearProducts();
      setState(() {
        _statusMessage = '✅ Products cleared! Now click "Seed Products"';
        _statusColor = Colors.orange;
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() => _isSeeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Seeder'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              color: _statusColor.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    if (_isSeeding)
                      const CircularProgressIndicator()
                    else
                      Icon(_getStatusIcon(), size: 48, color: _statusColor),
                    const SizedBox(height: 12),
                    Text(
                      _statusMessage,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _statusColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Seed All Button
            ElevatedButton.icon(
              onPressed: _isSeeding ? null : _seedAllData,
              icon: const Icon(Icons.cloud_upload),
              label: const Text('Seed All Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            
            // Individual Seed Buttons
            const Text(
              'Seed Individual Collections:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            
            ElevatedButton.icon(
              onPressed: _isSeeding ? null : _seedUsers,
              icon: const Icon(Icons.person),
              label: const Text('Seed Users'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            
            const SizedBox(height: 8),
            
            ElevatedButton.icon(
              onPressed: _isSeeding ? null : _seedProducts,
              icon: const Icon(Icons.inventory),
              label: const Text('Seed Products'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            
            const SizedBox(height: 8),
            
            ElevatedButton.icon(
              onPressed: _isSeeding ? null : _seedCustomers,
              icon: const Icon(Icons.store),
              label: const Text('Seed Customers'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            const Divider(),
            const Text(
              'Cleanup:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            
            OutlinedButton.icon(
              onPressed: _isSeeding ? null : _clearProducts,
              icon: const Icon(Icons.delete_sweep),
              label: const Text('Clear Products Only'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange,
                side: const BorderSide(color: Colors.orange),
              ),
            ),
            
            const Spacer(),
            
            // Clear Data Button
            OutlinedButton.icon(
              onPressed: _isSeeding ? null : _clearAllData,
              icon: const Icon(Icons.delete_forever),
              label: const Text('Clear All Test Data'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon() {
    if (_statusMessage.contains('✅')) return Icons.check_circle;
    if (_statusMessage.contains('❌')) return Icons.error;
    return Icons.info;
  }
}
