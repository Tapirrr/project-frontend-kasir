import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/shift_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../products/product_detail_screen.dart';
import '../products/product_form_screen.dart';
import '../shifts/shift_management_screen.dart';
import '../categories/category_screen.dart';
import '../users/user_management_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final shiftProvider = Provider.of<ShiftProvider>(context, listen: false);

    await Future.wait([
      productProvider.fetchProducts(),
      orderProvider.fetchOrders(),
      shiftProvider.fetchCurrentShift(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final shiftProvider = Provider.of<ShiftProvider>(context);
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Active Shift Status Banner
                _buildShiftBanner(shiftProvider),
                const SizedBox(height: 16),

                // 3. Metric Stats Cards
                const Text(
                  'Ringkasan Usaha UMKM',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Omzet',
                        value: AppFormatters.rupiah(orderProvider.totalRevenue),
                        icon: Icons.payments_rounded,
                        color: AppColors.primary,
                        bgColor: AppColors.primarySubtle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Transaksi',
                        value: '${orderProvider.totalCompletedOrders} Order',
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.secondary,
                        bgColor: AppColors.pegawaiBadgeBg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Produk Aktif',
                        value: '${productProvider.activeProductsCount} Item',
                        icon: Icons.inventory_2_rounded,
                        color: AppColors.success,
                        bgColor: AppColors.successBg,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Stok Menipis',
                        value: '${productProvider.lowStockCount} Item',
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.warning,
                        bgColor: AppColors.warningBg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 4. Quick Actions
                const Text(
                  'Aksi Cepat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildQuickActions(isAdmin),
                const SizedBox(height: 24),

                // 5. Recent Products Showcase
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Katalog Produk UMKM',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => widget.onNavigateTab(2), // go to catalog tab
                      child: const Text('View All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildProductPreviewList(productProvider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShiftBanner(ShiftProvider shiftProvider) {
    final hasShift = shiftProvider.hasActiveShift;
    final shift = shiftProvider.currentShift;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: hasShift ? AppColors.successBg : AppColors.warningBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasShift ? AppColors.success.withValues(alpha: 0.3) : AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasShift ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            color: hasShift ? AppColors.success : AppColors.warning,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasShift ? 'Shift Kasir Aktif' : 'Shift Kasir Belum Dibuka',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: hasShift ? AppColors.success : const Color(0xFFB45309),
                  ),
                ),
                Text(
                  hasShift
                      ? 'Modal kas awal: ${AppFormatters.rupiah(shift?.startingCash)}'
                      : 'Buka shift untuk mencatat modal kas masuk.',
                  style: TextStyle(
                    fontSize: 11,
                    color: hasShift ? AppColors.textSecondary : const Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ShiftManagementScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: hasShift ? Colors.white : AppColors.warning,
              foregroundColor: hasShift ? AppColors.textPrimary : Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              hasShift ? 'Shift Details' : 'Open Shift',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(bool isAdmin) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _buildActionItem(
          label: 'POS',
          icon: Icons.point_of_sale_rounded,
          color: AppColors.primary,
          onTap: () => widget.onNavigateTab(1),
        ),
        _buildActionItem(
          label: 'Catalog',
          icon: Icons.inventory_2_outlined,
          color: AppColors.secondary,
          onTap: () => widget.onNavigateTab(2),
        ),
        _buildActionItem(
          label: 'Categories',
          icon: Icons.category_outlined,
          color: AppColors.primaryDark,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoryScreen()),
            );
          },
        ),
        _buildActionItem(
          label: 'Shifts',
          icon: Icons.access_time_rounded,
          color: AppColors.primary,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShiftManagementScreen()),
            );
          },
        ),
        if (isAdmin) ...[
          _buildActionItem(
            label: '+ Product',
            icon: Icons.add_photo_alternate_outlined,
            color: AppColors.accent,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProductFormScreen()),
              );
            },
          ),
          _buildActionItem(
            label: 'Staff',
            icon: Icons.people_alt_outlined,
            color: AppColors.secondary,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UserManagementScreen()),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildActionItem({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductPreviewList(ProductProvider provider) {
    if (provider.isLoading && provider.products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (provider.products.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Text(
            'Belum ada produk terdaftar.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    // Show up to 4 preview items horizontally or in a list
    final previewList = provider.products.take(4).toList();

    return Column(
      children: previewList.map((product) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 48,
                height: 48,
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(Icons.storefront, color: AppColors.textMuted),
                      )
                    : Container(
                        color: AppColors.surfaceMuted,
                        child: const Icon(Icons.storefront, color: AppColors.textMuted),
                      ),
              ),
            ),
            title: Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            subtitle: Row(
              children: [
                Text(
                  AppFormatters.rupiah(product.price),
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(width: 8),
                Text(
                  '• Stok ${product.stock}',
                  style: TextStyle(
                    fontSize: 11,
                    color: product.isOutOfStock ? AppColors.error : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: product.id)),
              );
            },
          ),
        );
      }).toList(),
    );
  }
}
