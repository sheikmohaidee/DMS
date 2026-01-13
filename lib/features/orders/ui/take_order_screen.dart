import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/orders/models/order_item_model.dart';
import 'package:beez_dms/features/orders/models/order_model.dart' as order_models;
import 'package:beez_dms/features/orders/provider/order_provider.dart';
import 'package:beez_dms/features/orders/ui/widgets/free_product_selector.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/product_list_view_widget.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/customer_info_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Screen for taking new orders
class TakeOrderScreen extends ConsumerStatefulWidget {
  final Customer? customer; // Optional for order-first flow
  final String? routeId;

  const TakeOrderScreen({
    super.key,
    this.customer, // Optional
    this.routeId,
  });

  @override
  ConsumerState<TakeOrderScreen> createState() => _TakeOrderScreenState();
}

class _TakeOrderScreenState extends ConsumerState<TakeOrderScreen> {
  final Map<String, int> _selectedQuantities = {};
  final Map<String, int> _freeProductQuantities = {};
  bool _isLoading = false;
  Customer? _selectedCustomer; // For customer selection

  @override
  void initState() {
    super.initState();
    _selectedCustomer = widget.customer; // Initialize with passed customer if any
    
    // Set customer in provider for CustomerInfoWidget to work
    if (widget.customer != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedCustomerNotifier.notifier).state = widget.customer!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(allProducts);
    final user = ref.watch(userProvider);
    final customersAsync = ref.watch(customerProvider);
    final customers = customersAsync.value ?? [];

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Take Order',
        isVisibleBackArrow: true,
      ),
      body: Column(
        children: [
          // Customer selection or info header
          // Customer info header using standard widget
          if (_selectedCustomer != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
              child: CustomerInfoWidget(context, ref, displayShopName: true),
            ),

          // Add Free Product button (only show if customer is selected)
          if (_selectedCustomer != null)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              child: OutlinedButton.icon(
                onPressed: () => _showFreeProductSelector(context),
                icon: Icon(Icons.card_giftcard, color: Colors.green),
                label: Text(
                  'Add Free Product',
                  style: TextStyle(color: Colors.green),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.green),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

          // Free products summary (if any)
          if (_selectedCustomer != null && _freeProductQuantities.isNotEmpty)
            Container(
              margin: EdgeInsets.symmetric(horizontal: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.card_giftcard, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_freeProductQuantities.length} free product(s) added',
                      style: TextStyle(
                        color: Colors.green.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showFreeProductSelector(context),
                    child: Text('View'),
                  ),
                ],
              ),
            ),

          SizedBox(height: 8),

          // Products list (only show if customer is selected)
          if (_selectedCustomer != null)
            Expanded(
              child: products.isEmpty
                  ? Center(
                      child: Text('No products available'),
                    )
                  : ProductListView(
                      products: products,
                      selectedQuantities: _selectedQuantities,
                      onQuantityChanged: (product, quantity) {
                        setState(() {
                          if (quantity > 0) {
                            _selectedQuantities[product.id] = quantity;
                          } else {
                            _selectedQuantities.remove(product.id);
                          }
                        });
                      },
                      isFreeProduct: false,
                    ),
            )
          else
            Expanded(
              child: Center(
                child: Text(
                  'Please select a customer first',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),

          // Order summary and save button
          _buildBottomBar(context, user),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, dynamic user) {
    final products = ref.watch(productProvider);
    
    // Calculate totals
    double totalAmount = 0.0;
    int totalItems = 0;

    _selectedQuantities.forEach((productId, quantity) {
      final product = products.firstWhere(
        (p) => p.id == productId,
        orElse: () => Product.emptyProductModel,
      );
      if (product.id.isNotEmpty) {
        totalAmount += product.price * quantity;
        totalItems += quantity;
      }
    });

    final hasPaidItems = totalItems > 0;
    final hasFreeItems = _freeProductQuantities.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            offset: Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Items: $totalItems',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                  if (hasFreeItems)
                    Text(
                      'Free Items: ${_freeProductQuantities.length}',
                      style: TextStyle(fontSize: 14, color: Colors.green),
                    ),
                ],
              ),
              Text(
                '$CURRENCY${totalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: (hasPaidItems || hasFreeItems) && !_isLoading
                  ? () => _saveOrder(context, user, products)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Save Order',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFreeProductSelector(BuildContext context) {
    final products = ref.read(productProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FreeProductSelector(
        products: products,
        selectedQuantities: Map.from(_freeProductQuantities),
        onSave: (quantities) {
          setState(() {
            _freeProductQuantities.clear();
            _freeProductQuantities.addAll(quantities);
          });
        },
      ),
    );
  }

  Future<void> _saveOrder(
    BuildContext context,
    dynamic user,
    List<Product> products,
  ) async {
    if (user == null) {
      Fluttertoast.showToast(msg: 'User not found');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(orderRepositoryProvider);
      
      // Build order items (paid + free)
      final List<OrderItem> orderItems = [];

      // Add paid items
      _selectedQuantities.forEach((productId, quantity) {
        final product = products.firstWhere(
          (p) => p.id == productId,
          orElse: () => Product.emptyProductModel,
        );
        
        if (product.id.isNotEmpty) {
          orderItems.add(OrderItem(
            productId: product.id,
            productName: product.name,
            categoryName: product.category,
            unitPrice: product.price,
            quantity: quantity,
            isFreeProduct: false,
            taxes: product.taxes ?? [],
          ));
        }
      });

      // Add free items
      _freeProductQuantities.forEach((productId, quantity) {
        final product = products.firstWhere(
          (p) => p.id == productId,
          orElse: () => Product.emptyProductModel,
        );
        
        if (product.id.isNotEmpty) {
          orderItems.add(OrderItem(
            productId: product.id,
            productName: product.name,
            categoryName: product.category,
            unitPrice: 0.0,
            quantity: quantity,
            isFreeProduct: true,
            taxes: [],
          ));
        }
      });

      // Calculate totals
      final subTotal = orderItems
          .where((item) => !item.isFreeProduct)
          .fold(0.0, (sum, item) => sum + item.totalPrice);
      
      final taxAmount = orderItems
          .where((item) => !item.isFreeProduct)
          .fold(0.0, (sum, item) => sum + item.totalTax);
      
      final totalAmount = subTotal + taxAmount;

      // Create order
      final order = order_models.Order(
        orderId: '', // Will be generated by repository
        customerId: _selectedCustomer!.id,
        customerName: _selectedCustomer!.shopName,
        salesmanId: user.userId,
        routeId: widget.routeId ?? '',
        orderStatus: order_models.OrderStatus.pending,
        boardTime: Timestamp.now(),
        pendingTime: Timestamp.now(),
        totalAmount: totalAmount,
        subTotal: subTotal,
        taxAmount: taxAmount,
        paymentMode: 'none',
        items: orderItems,
        createdAt: Timestamp.now(),
      );

      final orderId = await repository.createOrder(order);

      Fluttertoast.showToast(
        msg: 'Order saved successfully!',
        backgroundColor: Colors.green,
      );

      if (context.mounted) {
        Navigator.pop(context, orderId);
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to save order: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
