class ShiftSummary {
  final double startingCash;
  final double cashSales;
  final double nonCashSales;
  final double expectedCash;
  final int totalTransactions;

  ShiftSummary({
    this.startingCash = 0.0,
    this.cashSales = 0.0,
    this.nonCashSales = 0.0,
    this.expectedCash = 0.0,
    this.totalTransactions = 0,
  });

  factory ShiftSummary.fromJson(Map<String, dynamic> json) {
    return ShiftSummary(
      startingCash: double.tryParse(json['starting_cash']?.toString() ?? '0') ?? 0.0,
      cashSales: double.tryParse(json['cash_sales']?.toString() ?? '0') ?? 0.0,
      nonCashSales: double.tryParse(json['non_cash_sales']?.toString() ?? '0') ?? 0.0,
      expectedCash: double.tryParse(json['expected_cash']?.toString() ?? '0') ?? 0.0,
      totalTransactions: json['total_transactions'] is int
          ? json['total_transactions']
          : int.tryParse(json['total_transactions']?.toString() ?? '0') ?? 0,
    );
  }
}

class ShiftModel {
  final int id;
  final int userId;
  final String? cashierName;
  final String shiftToken;
  final String? shiftPin;
  final double startingCash;
  final double actualCash;
  final double expectedCash;
  final double cashDifference;
  final String status; // 'OPEN' | 'CLOSED'
  final String? openedAt;
  final String? closedAt;
  final ShiftSummary? summary;

  ShiftModel({
    required this.id,
    required this.userId,
    this.cashierName,
    required this.shiftToken,
    this.shiftPin,
    required this.startingCash,
    this.actualCash = 0.0,
    this.expectedCash = 0.0,
    this.cashDifference = 0.0,
    required this.status,
    this.openedAt,
    this.closedAt,
    this.summary,
  });

  bool get isOpen => status.toUpperCase() == 'OPEN';

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    return ShiftModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      cashierName: json['cashier_name']?.toString() ?? json['name']?.toString(),
      shiftToken: json['shift_token']?.toString() ?? '',
      shiftPin: json['shift_pin']?.toString(),
      startingCash: double.tryParse(json['starting_cash']?.toString() ?? '0') ?? 0.0,
      actualCash: double.tryParse(json['actual_cash']?.toString() ?? '0') ?? 0.0,
      expectedCash: double.tryParse(json['expected_cash']?.toString() ?? '0') ?? 0.0,
      cashDifference: double.tryParse(json['cash_difference']?.toString() ?? '0') ?? 0.0,
      status: json['status']?.toString() ?? 'OPEN',
      openedAt: json['opened_at']?.toString(),
      closedAt: json['closed_at']?.toString(),
      summary: json['summary'] != null && json['summary'] is Map<String, dynamic>
          ? ShiftSummary.fromJson(json['summary'])
          : null,
    );
  }
}
