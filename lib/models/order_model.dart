class OrderItemModel {
  final int? id;
  final int productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final String? notes;

  OrderItemModel({
    this.id,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    this.notes,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      productId: json['product_id'] is int ? json['product_id'] : int.tryParse(json['product_id'].toString()) ?? 0,
      productName: json['product_name']?.toString() ?? '',
      unitPrice: double.tryParse(json['unit_price']?.toString() ?? '0') ?? 0.0,
      quantity: json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0.0,
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'product_id': productId,
      'quantity': quantity,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }
}

class OrderModel {
  final int id;
  final String orderNumber;
  final int? userId;
  final String? cashierName;
  final int? shiftId;
  final String customerName;
  final String orderSource;
  final double subtotal;
  final double discount;
  final double tax;
  final double totalAmount;
  final String paymentMethod; // 'CASH' | 'QRIS' | 'DEBIT' | 'TRANSFER'
  final double paidAmount;
  final double changeAmount;
  final String paymentStatus;
  final String orderStatus;
  final String receiptToken;
  final String? receiptUrl;
  final String? notes;
  final String? createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    this.userId,
    this.cashierName,
    this.shiftId,
    required this.customerName,
    this.orderSource = 'OFFLINE',
    required this.subtotal,
    this.discount = 0.0,
    this.tax = 0.0,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paidAmount,
    this.changeAmount = 0.0,
    this.paymentStatus = 'PAID',
    this.orderStatus = 'COMPLETED',
    required this.receiptToken,
    this.receiptUrl,
    this.notes,
    this.createdAt,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    List<OrderItemModel> parsedItems = [];
    if (json['items'] != null && json['items'] is List) {
      parsedItems = (json['items'] as List)
          .map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>))
          .toList();
    }

    return OrderModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      orderNumber: json['order_number']?.toString() ?? '',
      userId: json['user_id'] != null ? int.tryParse(json['user_id'].toString()) : null,
      cashierName: json['cashier_name']?.toString() ?? json['user_name']?.toString(),
      shiftId: json['shift_id'] != null ? int.tryParse(json['shift_id'].toString()) : null,
      customerName: json['customer_name']?.toString() ?? 'Pelanggan Umum',
      orderSource: json['order_source']?.toString() ?? 'OFFLINE',
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0.0,
      discount: double.tryParse(json['discount']?.toString() ?? '0') ?? 0.0,
      tax: double.tryParse(json['tax']?.toString() ?? '0') ?? 0.0,
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,
      paymentMethod: json['payment_method']?.toString() ?? 'CASH',
      paidAmount: double.tryParse(json['paid_amount']?.toString() ?? '0') ?? 0.0,
      changeAmount: double.tryParse(json['change_amount']?.toString() ?? '0') ?? 0.0,
      paymentStatus: json['payment_status']?.toString() ?? 'PAID',
      orderStatus: json['order_status']?.toString() ?? 'COMPLETED',
      receiptToken: json['receipt_token']?.toString() ?? '',
      receiptUrl: json['receipt_url']?.toString(),
      notes: json['notes']?.toString(),
      createdAt: json['created_at']?.toString(),
      items: parsedItems,
    );
  }
}
