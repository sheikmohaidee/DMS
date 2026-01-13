import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/orders/models/order_model.dart';
import 'package:beez_dms/features/orders/provider/order_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

/// Order detail screen with lifecycle actions
class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderByIdProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Order Details'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return Center(child: Text('Order not found'));
          }
          return _OrderDetailBody(order: order);
        },
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error loading order: $error'),
        ),
      ),
    );
  }
}

class _OrderDetailBody extends ConsumerWidget {
  final Order order;

  const _OrderDetailBody({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status header
                _StatusHeader(order: order),
                
                // Customer info
                _CustomerInfo(order: order),
                
                // Timeline
                _OrderTimeline(order: order),
                
                Divider(thickness: 8, color: Colors.grey.shade100),
                
                // Paid items
                _ItemsSection(
                  title: 'Paid Items',
                  items: order.paidItems,
                  isFree: false,
                ),
                
                // Free items
                if (order.freeItems.isNotEmpty) ...[
                  Divider(thickness: 1),
                  _ItemsSection(
                    title: 'Free Items',
                    items: order.freeItems,
                    isFree: true,
                  ),
                ],
                
                Divider(thickness: 8, color: Colors.grey.shade100),
                
                // Order summary
                _OrderSummary(order: order),
              ],
            ),
          ),
        ),
        
        // Action buttons
        _ActionButtons(order: order),
      ],
    );
  }
}

/// Status header
class _StatusHeader extends StatelessWidget {
  final Order order;

  const _StatusHeader({required this.order});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    IconData statusIcon;
    
    switch (order.orderStatus) {
      case OrderStatus.pending:
        statusColor = Colors.orange;
        statusIcon = Icons.pending_outlined;
        break;
      case OrderStatus.dispatched:
        statusColor = Colors.blue;
        statusIcon = Icons.local_shipping_outlined;
        break;
      case OrderStatus.completed:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle_outline;
        break;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      color: statusColor.withOpacity(0.1),
      child: Column(
        children: [
          Icon(statusIcon, size: 64, color: statusColor),
          SizedBox(height: 12),
          Text(
            order.orderStatus.name.toUpperCase(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Order #${order.orderId.substring(0, 12)}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Customer info section
class _CustomerInfo extends StatelessWidget {
  final Order order;

  const _CustomerInfo({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            order.customerName,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Order timeline showing lifecycle progress
class _OrderTimeline extends StatelessWidget {
  final Order order;

  const _OrderTimeline({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy\nhh:mm a');

    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Timeline',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          _TimelineItem(
            icon: Icons.receipt_long,
            title: 'Order Taken',
            time: dateFormat.format(order.boardTime.toDate()),
            isCompleted: true,
            color: Colors.green,
          ),
          _TimelineItem(
            icon: Icons.local_shipping,
            title: 'Dispatched',
            time: order.dispatchTime != null
                ? dateFormat.format(order.dispatchTime!.toDate())
                : 'Pending',
            isCompleted: order.dispatchTime != null,
            color: Colors.blue,
          ),
          _TimelineItem(
            icon: Icons.check_circle,
            title: 'Completed',
            time: order.completedTime != null
                ? dateFormat.format(order.completedTime!.toDate())
                : 'Pending',
            isCompleted: order.completedTime != null,
            color: Colors.green,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String time;
  final bool isCompleted;
  final Color color;
  final bool isLast;

  const _TimelineItem({
    required this.icon,
    required this.title,
    required this.time,
    required this.isCompleted,
    required this.color,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCompleted ? color : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                color: isCompleted ? color : Colors.grey.shade300,
              ),
          ],
        ),
        SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 13,
                    color: isCompleted ? Colors.grey.shade700 : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Items section (paid or free)
class _ItemsSection extends StatelessWidget {
  final String title;
  final List items;
  final bool isFree;

  const _ItemsSection({
    required this.title,
    required this.items,
    required this.isFree,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return SizedBox();

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isFree) Icon(Icons.card_giftcard, color: Colors.green, size: 20),
              if (isFree) SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isFree ? Colors.green : Colors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ...items.map((item) => Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '${item.quantity} × $CURRENCY${item.unitPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      isFree ? 'FREE' : '$CURRENCY${item.totalPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isFree ? Colors.green : Colors.black,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

/// Order summary section
class _OrderSummary extends StatelessWidget {
  final Order order;

  const _OrderSummary({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          _SummaryRow('Subtotal', order.subTotal ?? 0),
          if ((order.taxAmount ?? 0) > 0)
            _SummaryRow('Tax', order.taxAmount ?? 0),
          if ((order.discount ?? 0) > 0)
            _SummaryRow('Discount', -(order.discount ?? 0)),
          Divider(),
          _SummaryRow('Total', order.totalAmount, isBold: true, isLarge: true),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isBold;
  final bool isLarge;

  const _SummaryRow(
    this.label,
    this.amount, {
    this.isBold = false,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isLarge ? 18 : 15,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '$CURRENCY${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isLarge ? 18 : 15,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

/// Action buttons based on order status
class _ActionButtons extends ConsumerStatefulWidget {
  final Order order;

  const _ActionButtons({required this.order});

  @override
  ConsumerState<_ActionButtons> createState() => _ActionButtonsState();
}

class _ActionButtonsState extends ConsumerState<_ActionButtons> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    if (widget.order.orderStatus == OrderStatus.completed) {
      return SizedBox(); // No actions for completed orders
    }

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
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _handleAction,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.order.orderStatus == OrderStatus.pending
                ? Colors.blue
                : Colors.green,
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
                  widget.order.orderStatus == OrderStatus.pending
                      ? 'Mark as Dispatched'
                      : 'Deliver Order',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _handleAction() async {
    setState(() => _isLoading = true);

    try {
      final repository = ref.read(orderRepositoryProvider);

      if (widget.order.orderStatus == OrderStatus.pending) {
        await repository.markAsDispatched(widget.order.orderId);
        Fluttertoast.showToast(
          msg: 'Order marked as dispatched',
          backgroundColor: Colors.blue,
        );
      } else if (widget.order.orderStatus == OrderStatus.dispatched) {
        // Generate simple bill number from timestamp
        final billNo = 'B${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
        await repository.markAsCompleted(widget.order.orderId, billNo: billNo);
        
        Fluttertoast.showToast(
          msg: 'Order completed successfully!',
          backgroundColor: Colors.green,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to update order: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
