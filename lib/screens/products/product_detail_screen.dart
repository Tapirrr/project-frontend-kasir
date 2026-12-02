import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/product_model.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/app_snackbar.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductModel? _product;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final p = await productProvider.fetchProductById(widget.productId);
    if (mounted) {
      setState(() {
        _product = p;
        _isLoading = false;
      });
    }
  }

  void _handleDelete() async {
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Hapus Produk?',
      message: 'Apakah Anda yakin ingin menghapus "${_product?.name}"? Tindakan ini tidak dapat dibatalkan.',
      confirmText: 'Yes, Delete',
      cancelText: 'Cancel',
    );

    if (!confirmed || !mounted) return;

    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final success = await productProvider.deleteProduct(widget.productId);

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(context, 'Produk "${_product?.name}" berhasil dihapus');
      Navigator.of(context).pop();
    } else {
      AppSnackBar.showError(
        context,
        productProvider.errorMessage ?? 'Gagal menghapus produk.',
      );
    }
  }

  void _handleToggleVisibility() async {
    if (_product == null) return;
    final newStatus = !_product!.isActive;
    final productProvider = Provider.of<ProductProvider>(context, listen: false);

    final success = await productProvider.toggleVisibility(_product!.id, newStatus);
    if (!mounted) return;

    if (success) {
      setState(() {
        _product = _product!.copyWith(isActive: newStatus);
      });
      AppSnackBar.showSuccess(
        context,
        newStatus ? 'Produk sekarang tampil dan siap dijual di kasir' : 'Produk disembunyikan dari penjualan kasir',
      );
    } else {
      AppSnackBar.showError(context, productProvider.errorMessage ?? 'Gagal mengubah status');
    }
  }

  void _showQuickStockDialog() {
    if (_product == null) return;
    final controller = TextEditingController(text: _product!.stock.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Perbarui Jumlah Stok', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Produk: ${_product!.name}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Jumlah Stok Baru',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newStock = int.tryParse(controller.text.trim());
              if (newStock == null || newStock < 0) {
                AppSnackBar.showError(context, 'Masukkan angka stok yang valid');
                return;
              }

              Navigator.of(ctx).pop();
              final productProvider = Provider.of<ProductProvider>(context, listen: false);
              final success = await productProvider.updateStock(_product!.id, newStock);

              if (mounted) {
                if (success) {
                  setState(() {
                    _product = _product!.copyWith(stock: newStock);
                  });
                  AppSnackBar.showSuccess(context, 'Stok berhasil diperbarui menjadi $newStock');
                } else {
                  AppSnackBar.showError(context, productProvider.errorMessage ?? 'Gagal memperbarui stok');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final isAdmin = authProvider.isAdmin;

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Produk')),
        body: const Center(child: Text('Data produk tidak ditemukan.')),
      );
    }

    final p = _product!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: CircleAvatar(
              backgroundColor: Colors.white.withValues(alpha: 0.85),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
              if (isAdmin) ...[
                CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  child: IconButton(
                    icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                    onPressed: () async {
                      final updated = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => ProductFormScreen(product: p),
                        ),
                      );
                      if (updated == true) {
                        _loadDetail();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                    onPressed: _handleDelete,
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (p.imageUrl != null && p.imageUrl!.isNotEmpty)
                    Image.network(
                      p.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _buildPlaceholder(),
                    )
                  else
                    _buildPlaceholder(),

                  // Scrim overlay
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.15),
                    ),
                  ),

                  // Category badge on image
                  if (p.categoryName != null)
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          p.categoryName!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Product Details Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and SKU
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.isActive ? AppColors.successBg : AppColors.errorBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                p.isActive ? 'AKTIF DIJUAL' : 'DISEMBUNYIKAN',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: p.isActive ? AppColors.success : AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'SKU: ${p.sku}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 14),

                        // Price and Cost Price
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Harga Jual', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormatters.rupiah(p.price),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Cost Price (Only Admin can see!)
                            if (isAdmin)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Harga Modal (HPP)', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppFormatters.rupiah(p.costPrice),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      'Margin: +${p.profitMargin.toStringAsFixed(1)}%',
                                      style: const TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Stock Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: p.isOutOfStock
                                    ? AppColors.errorBg
                                    : (p.isLowStock ? AppColors.warningBg : AppColors.successBg),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                p.isOutOfStock
                                    ? Icons.error_outline_rounded
                                    : (p.isLowStock ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded),
                                color: p.isOutOfStock
                                    ? AppColors.error
                                    : (p.isLowStock ? AppColors.warning : AppColors.success),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Ketersediaan Stok', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                Text(
                                  '${p.stock} Unit',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: p.isOutOfStock
                                        ? AppColors.error
                                        : (p.isLowStock ? AppColors.warning : AppColors.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (isAdmin)
                          ElevatedButton.icon(
                            onPressed: _showQuickStockDialog,
                            icon: const Icon(Icons.edit_rounded, size: 16),
                            label: const Text('Update Stock', style: TextStyle(fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surfaceMuted,
                              foregroundColor: AppColors.textPrimary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Description Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Deskripsi Produk',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.description != null && p.description!.isNotEmpty
                              ? p.description!
                              : 'Tidak ada deskripsi untuk produk ini.',
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Admin Actions
                  if (isAdmin)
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
                          const Text(
                            'Kontrol Administrator',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _handleToggleVisibility,
                                  icon: Icon(
                                    p.isActive ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    size: 18,
                                    color: p.isActive ? AppColors.warning : AppColors.success,
                                  ),
                                  label: Text(
                                    p.isActive ? 'Hide' : 'Show',
                                    style: TextStyle(
                                      color: p.isActive ? AppColors.warning : AppColors.success,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    final updated = await Navigator.of(context).push<bool>(
                                      MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)),
                                    );
                                    if (updated == true) _loadDetail();
                                  },
                                  icon: const Icon(Icons.edit_rounded, size: 18),
                                  label: const Text('Edit Product', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Add to POS Cart button (for Cashier or Admin)
                  if (p.isActive && !p.isOutOfStock)
                    ElevatedButton.icon(
                      onPressed: () {
                        orderProvider.addToCart(p);
                        AppSnackBar.showSuccess(context, '1x "${p.name}" ditambahkan ke keranjang kasir');
                      },
                      icon: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white),
                      label: const Text(
                        'Add to POS Cart',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size(double.infinity, 50),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.primaryDark,
      child: const Center(
        child: Icon(Icons.storefront_rounded, size: 64, color: Colors.white54),
      ),
    );
  }
}
