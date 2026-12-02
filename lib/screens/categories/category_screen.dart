import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../models/category_model.dart';
import '../../constants/app_colors.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/app_snackbar.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
    });
  }

  void _showCategoryDialog({CategoryModel? category}) {
    final isEdit = category != null;
    final nameController = TextEditingController(text: category?.name ?? '');
    final descController = TextEditingController(text: category?.description ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isEdit ? 'Edit Kategori' : 'Tambah Kategori Baru',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: nameController,
              label: 'Nama Kategori *',
              hint: 'Makanan / Minuman / Snack',
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: descController,
              label: 'Keterangan (Opsional)',
              hint: 'Deskripsi kategori produk...',
              maxLines: 2,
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
              final name = nameController.text.trim();
              if (name.isEmpty) {
                AppSnackBar.showError(context, 'Nama kategori wajib diisi!');
                return;
              }

              Navigator.of(ctx).pop();
              final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);

              bool success;
              if (isEdit) {
                success = await categoryProvider.updateCategory(category.id, name, descController.text.trim());
              } else {
                success = await categoryProvider.createCategory(name, descController.text.trim());
              }

              if (mounted) {
                if (success) {
                  AppSnackBar.showSuccess(
                    context,
                    isEdit ? 'Kategori berhasil diperbarui!' : 'Kategori baru berhasil ditambahkan!',
                  );
                } else {
                  AppSnackBar.showError(context, categoryProvider.errorMessage ?? 'Gagal menyimpan kategori');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              isEdit ? 'Update' : 'Save',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _handleDelete(CategoryModel category) async {
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Delete Category?',
      message: 'Are you sure you want to delete category "${category.name}"?',
      confirmText: 'Yes, Delete',
      cancelText: 'Cancel',
    );

    if (!confirmed || !mounted) return;

    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    final success = await categoryProvider.deleteCategory(category.id);

    if (mounted) {
      if (success) {
        AppSnackBar.showSuccess(context, 'Kategori "${category.name}" berhasil dihapus');
      } else {
        AppSnackBar.showError(context, categoryProvider.errorMessage ?? 'Gagal menghapus kategori');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Kelola Kategori Produk',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showCategoryDialog(),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Category', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => categoryProvider.fetchCategories(),
        child: categoryProvider.isLoading && categoryProvider.categories.isEmpty
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : categoryProvider.categories.isEmpty
                ? const Center(child: Text('Belum ada kategori yang dibuat.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: categoryProvider.categories.length,
                    itemBuilder: (context, index) {
                      final cat = categoryProvider.categories[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primarySubtle,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.category_rounded, color: AppColors.primaryDark, size: 22),
                          ),
                          title: Text(
                            cat.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (cat.description != null && cat.description!.isNotEmpty)
                                Text(
                                  cat.description!,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              const SizedBox(height: 2),
                              Text(
                                '${cat.totalProducts} Produk Terkait',
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                          trailing: isAdmin
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, color: AppColors.secondary, size: 20),
                                      onPressed: () => _showCategoryDialog(category: cat),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                                      onPressed: () => _handleDelete(cat),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
