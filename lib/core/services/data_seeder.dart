import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

/// Service to programmatically seed Firestore with test data
/// Use this to quickly populate database without manual Firebase Console entry
class DataSeeder {
  final FirebaseFirestore _firestore;
  final Uuid _uuid = const Uuid();

  DataSeeder(this._firestore);

  /// Seed all collections with test data
  Future<void> seedAllData() async {
    print('🌱 Starting data seeding...');
    
    await seedUsers();
    await seedProducts();
    await seedCustomers();
    
    print('✅ Data seeding completed!');
  }

  /// Create test user for authentication
  Future<void> seedUsers() async {
    print('👤 Seeding users...');
    
    final user = {
      'userId': 'admin123',
      'name': 'Admin User',
      'phoneNo': '+919999999999',
      'role': 'admin',
      'deviceId': '',
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc('admin123')
        .set(user, SetOptions(merge: true));
    
    print('  ✓ Admin user created');
  }

  /// Seed products collection with test products
  Future<void> seedProducts() async {
    print('📦 Seeding products...');
    
    final products = [
      {
        'id': 'prod001',
        'name': 'Laptop',
        'description': 'High-performance laptop',
        'image': '',
        'price': 50000.0,
        'category': 'Electronics',
        'stock': 25,
        'mrp': 55000.0,
        'unit': {'type': 'pieces'},
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'prod002',
        'name': 'Mouse',
        'description': 'Wireless mouse',
        'image': '',
        'price': 500.0,
        'category': 'Electronics',
        'stock': 100,
        'mrp': 600.0,
        'unit': {'type': 'pieces'},
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'prod003',
        'name': 'Keyboard',
        'description': 'Mechanical keyboard',
        'image': '',
        'price': 1500.0,
        'category': 'Electronics',
        'stock': 50,
        'mrp': 1800.0,
        'unit': {'type': 'pieces'},
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'prod004',
        'name': 'Monitor',
        'description': '24-inch Full HD display',
        'image': '',
        'price': 12000.0,
        'category': 'Electronics',
        'stock': 20,
        'mrp': 14000.0,
        'unit': {'type': 'pieces'},
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'prod005',
        'name': 'Headphones',
        'description': 'Noise-cancelling headphones',
        'image': '',
        'price': 2000.0,
        'category': 'Electronics',
        'stock': 75,
        'mrp': 2500.0,
        'unit': {'type': 'pieces'},
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var product in products) {
      final productId = product['id'] as String;
      await _firestore
          .collection('products')
          .doc(productId)
          .set(product, SetOptions(merge: true)); // Use merge to update existing
      print('  ✓ Product: ${product['name']}');
    }
    
    print('  📦 ${products.length} products created/updated');
  }

  /// Seed customers collection with test customers
  Future<void> seedCustomers() async {
    print('🏪 Seeding customers...');
    
    final customers = [
      {
        'id': 'cust001',
        'name': 'Rajesh Kumar',
        'shopName': 'ABC Electronics',
        'phone': '+919123456789',
        'phoneNo': '+919123456789',
        'email': 'rajesh@abc.com',
        'address': '123 MG Road',
        'city': 'Mumbai',
        'routeId': 'route001',
        'gstNo': 'GST123456',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cust002',
        'name': 'Priya Sharma',
        'shopName': 'XYZ Store',
        'phone': '+919234567890',
        'phoneNo': '+919234567890',
        'email': 'priya@xyz.com',
        'address': '456 Park Street',
        'city': 'Delhi',
        'routeId': 'route001',
        'gstNo': 'GST789012',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cust003',
        'name': 'Amit Patel',
        'shopName': 'Tech Hub',
        'phone': '+919345678901',
        'phoneNo': '+919345678901',
        'email': 'amit@techhub.com',
        'address': '789 Commercial Complex',
        'city': 'Bangalore',
        'routeId': 'route002',
        'gstNo': '',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cust004',
        'name': 'Sneha Verma',
        'shopName': 'Digital World',
        'phone': '+919456789012',
        'phoneNo': '+919456789012',
        'email': 'sneha@digitalworld.com',
        'address': '321 Market Area',
        'city': 'Pune',
        'routeId': 'route002',
        'gstNo': 'GST345678',
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cust005',
        'name': 'Vikram Singh',
        'shopName': 'Elite Traders',
        'phone': '+919567890123',
        'phoneNo': '+919567890123',
        'email': 'vikram@elite.com',
        'address': '567 Business Park',
        'city': 'Hyderabad',
        'routeId': 'route003',
        'gstNo': 'GST901234',
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var customer in customers) {
      final customerId = _uuid.v4();
      await _firestore
          .collection('customers')
          .doc(customerId)
          .set(customer);
      print('  ✓ Customer: ${customer['shopName']}');
    }
    
    print('  🏪 ${customers.length} customers created');
  }

  /// Add a single product programmatically
  Future<String> addProduct({
    required String name,
    required double price,
    required String category,
    required int stock,
    required double mrp,
    required String unit,
  }) async {
    final productId = _uuid.v4();
    final product = {
      'id': productId,
      'name': name,
      'price': price,
      'category': category,
      'stock': stock,
      'mrp': mrp,
      'unit': unit,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('products').doc(productId).set(product);
    return productId;
  }

  /// Add a single customer programmatically
  Future<String> addCustomer({
    required String name,
    required String shopName,
    required String phone,
    required String email,
    required String address,
    required String city,
    required String routeId,
    String? gstNo,
  }) async {
    final customerId = _uuid.v4();
    final customer = {
      'id': customerId,
      'name': name,
      'shopName': shopName,
      'phone': phone,
      'phoneNo': phone,
      'email': email,
      'address': address,
      'city': city,
      'routeId': routeId,
      'gstNo': gstNo ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('customers').doc(customerId).set(customer);
    return customerId;
  }

  /// Clear all test data (use with caution!)
  Future<void> clearAllData() async {
    print('🗑️  Clearing all test data...');
    
    // This is a destructive operation - use only in development
    final collections = ['products', 'customers'];
    
    for (var collectionName in collections) {
      final snapshot = await _firestore.collection(collectionName).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      print('  ✓ Cleared $collectionName');
    }
    
    print('✅ All test data cleared');
  }

  /// Clear only products collection (useful for fixing schema issues)
  Future<void> clearProducts() async {
    print('🗑️  Clearing products...');
    
    final snapshot = await _firestore.collection('products').get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
    
    print('✅ Products cleared');
  }
}
