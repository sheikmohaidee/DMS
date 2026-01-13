import 'dart:developer';
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/sales/provider/sale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  final List<CartItem> _cancelledItems = [];

  List<CartItem> get getCancelledCart => _cancelledItems;

  // ---------------- ADD ITEM ----------------
  void addItem(CartItem newItem) {
    final index =
        state.indexWhere((item) => item.productId == newItem.productId);

    if (index >= 0) {
      final existingItem = state[index];

      state = [
        ...state
          ..[index] = existingItem.copyWith(
            // ✅ FIX: add quantity instead of overwriting
            quantity: newItem.quantity > 0
                ? existingItem.quantity + newItem.quantity
                : existingItem.quantity + 1,
          ),
      ];
    } else {
      state = [
        ...state,
        newItem.copyWith(
          quantity: newItem.quantity > 0 ? newItem.quantity : 1,
        ),
      ];
    }
  }

  // ---------------- ADD ALL ITEMS ----------------
  void addAllItems(List<CartItem> items, List<CartItem> cancelledItem) {
    clearCart();
    state = [...items];
    _cancelledItems.clear();
    _cancelledItems.addAll(cancelledItem);
  }

  // ---------------- GET CART ITEM ----------------
  CartItem? getCartItemById(String productId, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    return cartItems.firstWhere(
      (item) => item.productId == productId,
      orElse: () => CartItem.emptyCartModel,
    );
  }

  // ---------------- REMOVE ITEM ----------------
  Future<void> removeItem(
    CartItem? cartItem,
    WidgetRef ref, {
    required String productId,
  }) async {
    if (cartItem == null) return;

    final hasExistingSale = ref.watch(selectedSalesNotifier).saleId.isNotEmpty;

    // remove from cart
    if (state.length == 1 && hasExistingSale) {
      await _showDeleteOrderConfirmationDialog(ref, productId);
    } else {
      state = state.where((item) => item.productId != productId).toList();
    }

    // cancelled items (KEEP)
    if (cartItem.status == CartItemStatus.sold) {
      final index =
          _cancelledItems.indexWhere((e) => e.productId == cartItem.productId);

      if (index == -1) {
        _cancelledItems.add(cartItem);
      } else {
        _cancelledItems[index].quantity += cartItem.quantity;
      }
    }
  }

  // ---------------- BULK ADD ----------------
  void bulkAddQuantity(
    CartItem newItem, {
    required String productId,
    required int quantity,
    required int availableStock,
  }) {
    final index =
        state.indexWhere((item) => item.productId == newItem.productId);

    if (index >= 0) {
      state = state.map((item) {
        if (item.productId == productId) {
          final remaining = availableStock - item.quantity;
          final safeQty = quantity > remaining ? remaining : quantity;

          if (safeQty > 0) {
            return item.copyWith(quantity: item.quantity + safeQty);
          } else {
            log('Bulk add blocked: exceeds stock');
          }
        }
        return item;
      }).toList();
    } else {
      state = [...state, newItem];
    }
  }

  // ---------------- CONFIRM DELETE ORDER ----------------
  Future<void> _showDeleteOrderConfirmationDialog(
      WidgetRef ref, String productId) async {
    final shouldDelete = await showDialog<bool>(
      context: ref.context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Order?'),
        content: const Text('Are you sure you want to delete the order?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes')),
        ],
      ),
    );

    if (shouldDelete ?? false) {
      await _removeSalesTableInFirestore(ref);
      state = state.where((item) => item.productId != productId).toList();
    }
  }

  // ---------------- REMOVE SALES TABLE ----------------
  Future<void> _removeSalesTableInFirestore(WidgetRef ref) async {
    final firestore = ref.read(firestoreProvider);
    final saleId = ref.watch(selectedSalesNotifier).saleId;
    await firestore.collection(COLLECTION_SALES).doc(saleId).delete();
  }

  // ---------------- LOAD CART QTY UPDATE ----------------
  void updateLoadQuantity(String productId, int newQuantity) {
    state = state.map((item) {
      if (item.productId == productId) {
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();
  }

  // ---------------- REMOVE QUANTITY ----------------
  Future<void> removeQuantity(
    CartItem? cartItem,
    WidgetRef ref, {
    required String productId,
  }) async {
    if (cartItem == null) return;

    // cancelled logic (KEEP)
    if (cartItem.status == CartItemStatus.sold) {
      final index =
          _cancelledItems.indexWhere((e) => e.productId == cartItem.productId);

      if (index == -1) {
        _cancelledItems.add(cartItem.copyWith(quantity: 1));
      } else {
        _cancelledItems[index].quantity += 1;
      }
    }

    state = state.map((item) {
      if (item.productId == productId && item.quantity > 1) {
        return item.copyWith(quantity: item.quantity - 1);
      }
      return item;
    }).toList();
  }

  // ---------------- DELETE ITEM ----------------
  void deleteItem(String productId) {
    state = state.where((item) => item.productId != productId).toList();
  }

  void addQuantity(
    String productId,
    int routeClosingQty, {
    bool isPendingEdit = false,
    int existingQty = 0,
  }) {
    state = state.map((item) {
      if (item.productId != productId) return item;
      final effectiveStock = routeClosingQty;
      if (item.quantity < effectiveStock) {
        return item.copyWith(quantity: item.quantity + 1);
      }

      return item;
    }).toList();
  }

  // ---------------- CLEAR CART ----------------
  void clearCart() {
    state = [];
    _cancelledItems.clear();
  }

  // ---------------- TOTAL ----------------
  double get total => state.fold(0, (sum, item) => sum + item.totalPrice);

  int get itemCount => state.fold(0, (count, item) => count + item.quantity);
}

// ---------------- PROVIDERS ----------------
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);

final cartTotalProvider = Provider<double>((ref) {
  final cartItems = ref.watch(cartProvider);
  return cartItems.fold(
      0, (total, item) => total + (item.price * item.quantity));
});

final getAllCartItems = Provider<List<CartItem>>((ref) {
  return ref.watch(cartProvider);
});

final cartItemCountProvider = Provider<int>((ref) {
  final cartItems = ref.watch(cartProvider);
  return cartItems.fold(0, (count, item) => count + item.quantity);
});
