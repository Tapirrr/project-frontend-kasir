import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/app_snackbar.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final o = await orderProvider.fetchOrderById(widget.orderId);
    if (mounted) {
      setState(() {
        _order = o;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Struk Transaksi')),
        body: const Center(child: Text('Data transaksi tidak ditemukan.')),
      );
    }

    final o = _order!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Struk Transaksi Digital',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Thermal Receipt Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Receipt Header
                  const Center(
                    child: Text(
                      'KASIR',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _DottedLine(),
                  const SizedBox(height: 12),

                  // Order Meta
                  _buildMetaRow('No. Nota', o.orderNumber),
                  _buildMetaRow('Tanggal', AppFormatters.dateTime(o.createdAt)),
                  _buildMetaRow('Kasir', o.cashierName ?? 'Kasir Utama'),
                  _buildMetaRow('Pelanggan', o.customerName),
                  _buildMetaRow('Metode', o.paymentMethod),
                  _buildMetaRow('Status Pesanan', o.orderStatus),
                  _buildMetaRow('Status Pembayaran', o.paymentStatus),

                  const SizedBox(height: 12),
                  const _DottedLine(),
                  const SizedBox(height: 12),

                  // Items List Header
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ITEM PESANAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                      Text('SUBTOTAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Items
                  ...o.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.productName,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ),
                              Text(
                                AppFormatters.rupiah(item.subtotal),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          Text(
                            '${item.quantity} x ${AppFormatters.rupiah(item.unitPrice)}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 8),
                  const _DottedLine(),
                  const SizedBox(height: 12),

                  // Totals
                  _buildCalculationRow('Subtotal', AppFormatters.rupiah(o.subtotal)),
                  if (o.discount > 0)
                    _buildCalculationRow('Diskon', '- ${AppFormatters.rupiah(o.discount)}', isDiscount: true),
                  if (o.tax > 0)
                    _buildCalculationRow('Pajak (PPN)', AppFormatters.rupiah(o.tax)),

                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL PEMBAYARAN',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        AppFormatters.rupiah(o.totalAmount),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Cash paid & Change
                  _buildCalculationRow('Uang Diterima (${o.paymentMethod})', AppFormatters.rupiah(o.paidAmount)),
                  _buildCalculationRow('Kembalian', AppFormatters.rupiah(o.changeAmount), isBold: true),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Order Status & Payment Status Controls (Backend Features)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kelola Status Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () async {
                      final newStatus = o.orderStatus == 'COMPLETED' ? 'CANCELLED' : 'COMPLETED';
                      final success = await Provider.of<OrderProvider>(context, listen: false).updateOrderStatus(o.id, newStatus);
                      if (!mounted) return;
                      if (success) {
                        AppSnackBar.showSuccess(context, 'Status pesanan diubah menjadi $newStatus');
                        _loadDetail();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      o.orderStatus == 'COMPLETED' ? 'Cancel Order' : 'Complete Order',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: () {
                AppSnackBar.showSuccess(context, 'Struk digital siap dicetak via printer thermal Bluetooth');
              },
              icon: const Icon(Icons.print_rounded, color: Colors.white, size: 18),
              label: const Text('Print', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildCalculationRow(String label, String value, {bool isDiscount = false, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isDiscount ? AppColors.error : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: isDiscount ? AppColors.error : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DottedLine extends StatelessWidget {
  const _DottedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 5.0;
        const dashSpace = 4.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return const SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.border),
              ),
            );
          }),
        );
      },
    );
  }
}
