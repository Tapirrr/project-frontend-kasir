import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  String? notes;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.notes,
  });

  double get subtotal => product.price * quantity;
}

class OrderProvider extends ChangeNotifier {
  // Cart state for POS
  final List<CartItem> _cart = [];
  double _discount = 0.0;
  double _taxRate = 0.0; // 0% default
  String _customerName = 'Pelanggan Umum';
  String _paymentMethod = 'CASH'; // CASH, QRIS, DEBIT, TRANSFER

  // Orders list state
  List<OrderModel> _orders = [];
  OrderModel? _selectedOrder;
  OrderModel? _lastCreatedOrder;
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItem> get cart => _cart;
  double get discount => _discount;
  double get taxRate => _taxRate;
  String get customerName => _customerName;
  String get paymentMethod => _paymentMethod;

  List<OrderModel> get orders => _orders;
  OrderModel? get selectedOrder => _selectedOrder;
  OrderModel? get lastCreatedOrder => _lastCreatedOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Cart Calculations
  int get totalItemsInCart => _cart.fold(0, (sum, item) => sum + item.quantity);
  double get cartSubtotal => _cart.fold(0.0, (sum, item) => sum + item.subtotal);
  double get discountAmount => _discount > cartSubtotal ? cartSubtotal : _discount;
  double get taxableAmount => cartSubtotal - discountAmount;
  double get taxAmount => taxableAmount > 0 ? (taxableAmount * _taxRate / 100) : 0.0;
  double get grandTotal => taxableAmount + taxAmount;

  // UMKM Statistics
  double get totalRevenue => _orders.fold(0.0, (sum, o) => sum + o.totalAmount);
  int get totalCompletedOrders => _orders.length;

  void addToCart(ProductModel product) {
    final existingIndex = _cart.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      if (_cart[existingIndex].quantity < product.stock) {
        _cart[existingIndex].quantity++;
      }
    } else {
      if (product.stock > 0) {
        _cart.add(CartItem(product: product, quantity: 1));
      }
    }
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(int productId, int newQuantity) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (newQuantity <= 0) {
        _cart.removeAt(index);
      } else {
        final availableStock = _cart[index].product.stock;
        _cart[index].quantity = newQuantity > availableStock ? availableStock : newQuantity;
      }
      notifyListeners();
    }
  }

  void updateItemNotes(int productId, String? notes) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _cart[index].notes = notes;
      notifyListeners();
    }
  }

  void setDiscount(double discount) {
    _discount = discount;
    notifyListeners();
  }

  void setTaxRate(double taxRate) {
    _taxRate = taxRate;
    notifyListeners();
  }

  void setCustomerName(String name) {
    _customerName = name.isEmpty ? 'Pelanggan Umum' : name;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _discount = 0.0;
    _taxRate = 0.0;
    _customerName = 'Pelanggan Umum';
    _paymentMethod = 'CASH';
    notifyListeners();
  }

  // Create Transaction / Checkout
  Future<bool> checkout({
    required double paidAmount,
    String? notes,
    int? shiftId,
  }) async {
    if (_cart.isEmpty) {
      _errorMessage = 'Keranjang belanja masih kosong!';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final itemsPayload = _cart.map((item) {
        return {
          'product_id': item.product.id,
          'quantity': item.quantity,
          if (item.notes != null && item.notes!.isNotEmpty) 'notes': item.notes,
        };
      }).toList();

      final body = {
        'customer_name': _customerName.trim(),
        'order_source': 'OFFLINE',
        'payment_method': _paymentMethod,
        'paid_amount': paidAmount,
        'discount': discountAmount,
        'tax_rate': _taxRate,
        'tax': taxAmount,
        'notes': notes?.trim(),
        'shift_id': shiftId,
        'items': itemsPayload,
      };

      final res = await ApiService.post(ApiConstants.orders, body);
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        _lastCreatedOrder = OrderModel.fromJson(res.data['data']);
        clearCart();
        await fetchOrders();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memproses transaksi: $e';
      notifyListeners();
      return false;
    }
  }

  // Fetch Order History
  Future<void> fetchOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get(ApiConstants.orders);
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        final List list = res.data['data'];
        _orders = list.map((item) => OrderModel.fromJson(item)).toList();
      } else {
        _errorMessage = res.message;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat transaksi: $e';
    }
    notifyListeners();
  }

  // Detail Order
  Future<OrderModel?> fetchOrderById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get(ApiConstants.orderDetail(id));
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        _selectedOrder = OrderModel.fromJson(res.data['data']);
        notifyListeners();
        return _selectedOrder;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat detail transaksi: $e';
      notifyListeners();
      return null;
    }
  }

  // Update Status Pesanan (PENDING, PROCESSING, COMPLETED, CANCELLED)
  Future<bool> updateOrderStatus(int id, String newStatus) async {
    try {
      final res = await ApiService.patch(ApiConstants.orderStatus(id), {
        'order_status': newStatus,
      });

      if (res.isSuccess) {
        await fetchOrders();
        await fetchOrderById(id);
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Gagal memperbarui status: $e';
      notifyListeners();
      return false;
    }
  }

  // Update Status Pembayaran (UNPAID, PAID, FAILED, REFUNDED)
  Future<bool> updatePaymentStatus(int id, String newStatus) async {
    try {
      final res = await ApiService.patch(ApiConstants.orderPayment(id), {
        'payment_status': newStatus,
      });

      if (res.isSuccess) {
        await fetchOrders();
        await fetchOrderById(id);
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Gagal memperbarui status pembayaran: $e';
      notifyListeners();
      return false;
    }
  }

  // Struk Digital Publik via Token
  Future<Map<String, dynamic>?> fetchReceiptByToken(String token) async {
    try {
      final res = await ApiService.get(ApiConstants.receipt(token));
      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        return res.data['data'];
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
