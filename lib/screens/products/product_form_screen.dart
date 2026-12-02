import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../constants/app_colors.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/app_snackbar.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _priceController;
  late TextEditingController _costPriceController;
  late TextEditingController _stockController;
  late TextEditingController _descriptionController;

  int? _selectedCategoryId;
  bool _isActive = true;
  XFile? _pickedImage;
  Uint8List? _pickedImageBytes;
  bool _isLoading = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _priceController = TextEditingController(text: p != null ? p.price.toStringAsFixed(0) : '');
    _costPriceController = TextEditingController(text: p != null ? p.costPrice.toStringAsFixed(0) : '0');
    _stockController = TextEditingController(text: p != null ? p.stock.toString() : '0');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _selectedCategoryId = p?.categoryId;
    _isActive = p?.isActive ?? true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: source, imageQuality: 85);
      if (file != null) {
        final bytes = await file.readAsBytes();
        setState(() {
          _pickedImage = file;
          _pickedImageBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.showError(context, 'Gagal memilih gambar: $e');
      }
    }
  }

  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Photo Source',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primarySubtle, shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                ),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.pegawaiBadgeBg, shape: BoxShape.circle),
                  child: const Icon(Icons.photo_library_rounded, color: AppColors.secondary),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final costPrice = double.tryParse(_costPriceController.text.trim()) ?? 0.0;
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;

    setState(() => _isLoading = true);
    final productProvider = Provider.of<ProductProvider>(context, listen: false);

    bool success;
    if (_isEdit) {
      success = await productProvider.updateProduct(
        id: widget.product!.id,
        name: _nameController.text.trim(),
        categoryId: _selectedCategoryId,
        sku: _skuController.text.trim(),
        description: _descriptionController.text.trim(),
        price: price,
        costPrice: costPrice,
        stock: stock,
        isActive: _isActive,
        imageFile: _pickedImage,
      );
    } else {
      success = await productProvider.createProduct(
        name: _nameController.text.trim(),
        categoryId: _selectedCategoryId,
        sku: _skuController.text.trim(),
        description: _descriptionController.text.trim(),
        price: price,
        costPrice: costPrice,
        stock: stock,
        isActive: _isActive,
        imageFile: _pickedImage,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      AppSnackBar.showSuccess(
        context,
        _isEdit ? 'Produk berhasil diperbarui!' : 'Produk baru berhasil ditambahkan!',
      );
      Navigator.of(context).pop(true);
    } else {
      AppSnackBar.showError(
        context,
        productProvider.errorMessage ?? 'Gagal menyimpan data produk.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Produk' : 'Tambah Produk Baru',
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Image Upload Picker Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.photo_camera_rounded, color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Foto Produk (Cloudinary Upload)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _showImagePickerModal,
                      child: Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), style: BorderStyle.solid),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _pickedImageBytes != null
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.memory(_pickedImageBytes!, fit: BoxFit.cover),
                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.7),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.edit, color: Colors.white, size: 14),
                                          SizedBox(width: 4),
                                          Text('Change Photo', style: TextStyle(color: Colors.white, fontSize: 11)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : (widget.product?.imageUrl != null && widget.product!.imageUrl!.isNotEmpty)
                                ? Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.network(
                                        widget.product!.imageUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => _buildPickPrompt(),
                                      ),
                                      Positioned(
                                        bottom: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.7),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.edit, color: Colors.white, size: 14),
                                              SizedBox(width: 4),
                                              Text('Change Photo', style: TextStyle(color: Colors.white, fontSize: 11)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : _buildPickPrompt(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. Product Details Inputs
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
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nama Produk *',
                      hint: 'Contoh: Es Teh Manis Jumbo / Nasi Goreng',
                      prefixIcon: Icons.fastfood_outlined,
                      validator: (v) => v == null || v.trim().isEmpty ? 'Nama produk wajib diisi' : null,
                    ),
                    const SizedBox(height: 14),

                    // Category Dropdown
                    const Text(
                      'Kategori Produk',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<int?>(
                      initialValue: _selectedCategoryId,
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('No Category', style: TextStyle(fontSize: 14)),
                        ),
                        ...categoryProvider.categories.map((cat) {
                          return DropdownMenuItem<int?>(
                            value: cat.id,
                            child: Text(cat.name, style: const TextStyle(fontSize: 14)),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() => _selectedCategoryId = val);
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.category_outlined, size: 20, color: AppColors.textSecondary),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(
                      controller: _skuController,
                      label: 'Kode SKU / Barcode',
                      hint: 'Dikosongkan jika otomatis (SKU-XXXXXX)',
                      prefixIcon: Icons.qr_code_rounded,
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _priceController,
                            label: 'Harga Jual (Rp) *',
                            hint: '15000',
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.attach_money_rounded,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                              if (double.tryParse(v) == null) return 'Angka tidak valid';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _costPriceController,
                            label: 'Harga Modal HPP (Rp)',
                            hint: '10000',
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.money_off_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(
                      controller: _stockController,
                      label: 'Jumlah Stok Awal',
                      hint: '10',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.inventory_rounded,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Stok wajib diisi';
                        if (int.tryParse(v) == null) return 'Angka tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(
                      controller: _descriptionController,
                      label: 'Deskripsi Produk',
                      hint: 'Tuliskan deskripsi rasa, porsi, atau catatan produk...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),

                    // Status Switch
                    SwitchListTile(
                      title: const Text('Status Dijual', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        _isActive ? 'Produk aktif dan muncul di kasir' : 'Produk disembunyikan dari transaksi kasir',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      value: _isActive,
                      activeThumbColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) {
                        setState(() => _isActive = val);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: _isEdit ? 'Save Changes' : 'Add Product',
                isLoading: _isLoading,
                onPressed: _handleSubmit,
                icon: Icons.save_rounded,
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPickPrompt() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add_a_photo_rounded, color: AppColors.primary, size: 32),
        ),
        const SizedBox(height: 10),
        const Text(
          'Tap to choose or take a photo',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        const Text(
          'Mendukung JPG, PNG (Maks 5 MB)',
          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
