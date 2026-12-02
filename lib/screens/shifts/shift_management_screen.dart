import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/shift_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';

class ShiftManagementScreen extends StatefulWidget {
  const ShiftManagementScreen({super.key});

  @override
  State<ShiftManagementScreen> createState() => _ShiftManagementScreenState();
}

class _ShiftManagementScreenState extends State<ShiftManagementScreen> {
  final _startingCashController = TextEditingController(text: '50000');
  final _actualCashController = TextEditingController();
  final _notesController = TextEditingController();
  final _openPinController = TextEditingController();
  final _closePinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final shiftProvider = Provider.of<ShiftProvider>(context, listen: false);
    await Future.wait([
      shiftProvider.fetchCurrentShift(),
      shiftProvider.fetchShiftHistory(),
    ]);
  }

  @override
  void dispose() {
    _startingCashController.dispose();
    _actualCashController.dispose();
    _notesController.dispose();
    _openPinController.dispose();
    _closePinController.dispose();
    super.dispose();
  }

  void _handleOpenShift() async {
    final startingCash = double.tryParse(_startingCashController.text.trim()) ?? 0.0;
    final pin = _openPinController.text.trim();
    if (pin.isEmpty) {
      AppSnackBar.showError(context, 'PIN Shift kasir (4-6 digit angka) wajib diisi!');
      return;
    }
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      AppSnackBar.showError(context, 'PIN Shift harus berupa 4-6 digit angka!');
      return;
    }

    final shiftProvider = Provider.of<ShiftProvider>(context, listen: false);
    final success = await shiftProvider.openShift(
      startingCash: startingCash,
      shiftPin: pin,
    );
    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, 'Shift kasir berhasil dibuka dengan modal ${AppFormatters.rupiah(startingCash)}');
      _openPinController.clear();
      _loadData();
    } else {
      AppSnackBar.showError(context, shiftProvider.errorMessage ?? 'Gagal membuka shift');
    }
  }

  void _handleCloseShift() async {
    final actualCash = double.tryParse(_actualCashController.text.trim());
    if (actualCash == null || actualCash < 0) {
      AppSnackBar.showError(context, 'Masukkan jumlah uang fisik aktual di laci');
      return;
    }

    final pin = _closePinController.text.trim();
    if (pin.isEmpty) {
      AppSnackBar.showError(context, 'PIN Shift wajib dimasukkan untuk menutup shift!');
      return;
    }
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      AppSnackBar.showError(context, 'PIN Shift harus berupa 4-6 digit angka!');
      return;
    }

    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Close Cashier Shift?',
      message: 'Make sure all cashier transactions for this session are recorded before closing the shift.',
      confirmText: 'Yes, Close Shift',
      cancelText: 'Cancel',
      confirmColor: AppColors.primary,
      icon: Icons.lock_clock_rounded,
    );

    if (!confirmed || !mounted) return;

    final shiftProvider = Provider.of<ShiftProvider>(context, listen: false);
    final success = await shiftProvider.closeShift(
      actualCash: actualCash,
      notes: _notesController.text.trim(),
      shiftPin: pin,
    );

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, 'Shift kasir berhasil ditutup.');
      _actualCashController.clear();
      _notesController.clear();
      _closePinController.clear();
      _loadData();
    } else {
      AppSnackBar.showError(context, shiftProvider.errorMessage ?? 'Gagal menutup shift');
    }
  }

  @override
  Widget build(BuildContext context) {
    final shiftProvider = Provider.of<ShiftProvider>(context);
    final hasShift = shiftProvider.hasActiveShift;
    final shift = shiftProvider.currentShift;
    final summary = shift?.summary;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Manajemen Shift Kasir',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Current Shift Card
              if (hasShift && shift != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: AppColors.successBg,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.timer_rounded, color: AppColors.success, size: 20),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Shift Sedang Aktif',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'OPEN',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Dibuka pada: ${AppFormatters.dateTime(shift.openedAt)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 14),

                      // Metrics
                      _buildShiftRow('Modal Kas Awal:', AppFormatters.rupiah(summary?.startingCash ?? shift.startingCash)),
                      _buildShiftRow('Penjualan Tunai (Cash):', AppFormatters.rupiah(summary?.cashSales ?? 0)),
                      _buildShiftRow('Penjualan Non-Tunai:', AppFormatters.rupiah(summary?.nonCashSales ?? 0)),
                      _buildShiftRow('Total Transaksi:', '${summary?.totalTransactions ?? 0} Transaksi'),
                      if (shift.shiftPin != null && shift.shiftPin!.isNotEmpty)
                        _buildShiftRow('PIN Keamanan Shift:', shift.shiftPin!),
                      const SizedBox(height: 8),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 8),
                      _buildShiftRow(
                        'Estimasi Kas di Laci:',
                        AppFormatters.rupiah(summary?.expectedCash ?? shift.startingCash),
                        isHighlight: true,
                      ),

                      const SizedBox(height: 20),
                      const Text(
                        'Form Tutup Shift',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _actualCashController,
                        label: 'Uang Fisik Kas Aktual di Laci (Rp) *',
                        hint: 'Contoh: 250000',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.payments_outlined,
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: _closePinController,
                        label: 'PIN Shift Kasir (4-6 angka) *',
                        hint: '••••',
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.pin_outlined,
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: _notesController,
                        label: 'Catatan Shift (Opsional)',
                        hint: 'Keterangan selisih atau serah terima...',
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'Close Shift Now',
                        isLoading: shiftProvider.isLoading,
                        onPressed: _handleCloseShift,
                        backgroundColor: AppColors.error,
                        icon: Icons.lock_clock_rounded,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Open Shift Form
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: AppColors.warningBg,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.lock_open_rounded, color: AppColors.warning, size: 24),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Buka Shift Baru',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Masukkan modal uang kas awal di laci',
                                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: _startingCashController,
                        label: 'Modal Kas Masuk (Starting Cash Rp) *',
                        hint: '50000',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.account_balance_wallet_outlined,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _openPinController,
                        label: 'PIN Shift Kasir (4-6 angka) *',
                        hint: 'Contoh: 1234',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.pin_outlined,
                      ),
                      const SizedBox(height: 18),
                      CustomButton(
                        text: 'Open Shift',
                        isLoading: shiftProvider.isLoading,
                        onPressed: _handleOpenShift,
                        icon: Icons.play_arrow_rounded,
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // 2. Shift History List
              const Text(
                'Riwayat Shift Kasir',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),

              if (shiftProvider.shiftHistory.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text('Belum ada riwayat shift.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  ),
                )
              else
                ...shiftProvider.shiftHistory.map((s) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.cashierName != null ? 'Kasir: ${s.cashierName}' : 'Shift #${s.id}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: s.isOpen ? AppColors.successBg : AppColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                s.status,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: s.isOpen ? AppColors.success : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Buka: ${AppFormatters.dateTime(s.openedAt)}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        if (s.closedAt != null)
                          Text(
                            'Tutup: ${AppFormatters.dateTime(s.closedAt)}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Modal: ${AppFormatters.rupiah(s.startingCash)}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                            if (!s.isOpen)
                              Text(
                                'Selisih Kas: ${AppFormatters.rupiah(s.cashDifference)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: s.cashDifference >= 0 ? AppColors.success : AppColors.error,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShiftRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isHighlight ? 13 : 12,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              color: isHighlight ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 15 : 12,
              fontWeight: FontWeight.bold,
              color: isHighlight ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
