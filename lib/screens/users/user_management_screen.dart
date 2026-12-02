import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../constants/app_colors.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/app_snackbar.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showUserFormDialog({UserModel? user}) {
    final isEdit = user != null;
    final nameController = TextEditingController(text: user?.name ?? '');
    final usernameController = TextEditingController(text: user?.username ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    final phoneController = TextEditingController(text: user?.phone ?? '');
    final pinController = TextEditingController(text: user?.pin ?? '');
    final passwordController = TextEditingController();
    String selectedRole = user?.role ?? 'pegawai';
    bool isActive = user?.isActive ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              isEdit ? 'Edit Akun Pegawai' : 'Tambah Pegawai Baru',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    controller: nameController,
                    label: 'Nama Lengkap *',
                    hint: 'Contoh: Ahmad Kasir',
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    controller: usernameController,
                    label: 'Username *',
                    hint: 'ahmad',
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    controller: emailController,
                    label: 'Email *',
                    hint: 'ahmad@kasir.com',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    controller: phoneController,
                    label: 'No. WhatsApp / HP',
                    hint: '08123456789',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    controller: passwordController,
                    label: isEdit ? 'Password Baru (Kosongkan jika tetap)' : 'Password *',
                    hint: '••••••••',
                    obscureText: true,
                  ),
                  if (selectedRole == 'pegawai') ...[
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: pinController,
                      label: 'PIN Kasir (4-6 angka)',
                      hint: '1234',
                      keyboardType: TextInputType.number,
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text('Role Pengguna', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Cashier / Staff'),
                        selected: selectedRole == 'pegawai',
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selectedRole == 'pegawai' ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                        onSelected: (val) {
                          if (val) setDialogState(() => selectedRole = 'pegawai');
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Admin'),
                        selected: selectedRole == 'admin',
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selectedRole == 'admin' ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                        onSelected: (val) {
                          if (val) setDialogState(() => selectedRole = 'admin');
                        },
                      ),
                    ],
                  ),
                  if (isEdit) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Status Aktif', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      value: isActive,
                      activeThumbColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) => setDialogState(() => isActive = val),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  final username = usernameController.text.trim();
                  final email = emailController.text.trim();
                  final password = passwordController.text;
                  final pin = pinController.text.trim();

                  if (name.isEmpty || email.isEmpty) {
                    AppSnackBar.showError(context, 'Nama dan email wajib diisi!');
                    return;
                  }

                  if (!isEdit && password.isEmpty) {
                    AppSnackBar.showError(context, 'Password wajib diisi untuk akun baru!');
                    return;
                  }

                  if (selectedRole == 'pegawai' && pin.isNotEmpty && !RegExp(r'^\d{4,6}$').hasMatch(pin)) {
                    AppSnackBar.showError(context, 'PIN Kasir harus berupa 4-6 digit angka!');
                    return;
                  }

                  Navigator.of(ctx).pop();
                  final userProvider = Provider.of<UserProvider>(context, listen: false);

                  bool success;
                  if (isEdit) {
                    success = await userProvider.updateUser(
                      id: user.id,
                      name: name,
                      username: username.isNotEmpty ? username : null,
                      email: email,
                      password: password.isNotEmpty ? password : null,
                      pin: pin.isNotEmpty ? pin : null,
                      role: selectedRole,
                      phone: phoneController.text.trim(),
                      isActive: isActive,
                    );
                  } else {
                    success = await userProvider.createUser(
                      name: name,
                      username: username.isNotEmpty ? username : name,
                      email: email,
                      password: password,
                      pin: pin.isNotEmpty ? pin : (selectedRole == 'pegawai' ? '1234' : null),
                      role: selectedRole,
                      phone: phoneController.text.trim(),
                    );
                  }

                  if (!mounted) return;
                  if (success) {
                    AppSnackBar.showSuccess(
                      context,
                      isEdit ? 'Akun berhasil diperbarui!' : 'Akun pegawai berhasil dibuat!',
                    );
                  } else {
                    AppSnackBar.showError(context, userProvider.errorMessage ?? 'Gagal menyimpan data akun');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  isEdit ? 'Save' : 'Create Account',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleDelete(UserModel user) async {
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Delete / Deactivate Employee?',
      message: 'Are you sure you want to remove account "${user.name}"? If user has recorded transactions, status will be set to inactive.',
      confirmText: 'Yes, Delete',
      cancelText: 'Cancel',
    );

    if (!confirmed || !mounted) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final success = await userProvider.deleteUser(user.id);

    if (mounted) {
      if (success) {
        AppSnackBar.showSuccess(context, 'Akun "${user.name}" berhasil dihapus/dinonaktifkan');
      } else {
        AppSnackBar.showError(context, userProvider.errorMessage ?? 'Gagal menghapus pegawai');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Manajemen Pegawai & Staf',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUserFormDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Employee', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Filter & Search
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => userProvider.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, username, atau email...',
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All Roles'),
                      selected: userProvider.roleFilter == null,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: userProvider.roleFilter == null ? Colors.white : AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => userProvider.setRoleFilter(null),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: const Text('Cashier (Staff)'),
                      selected: userProvider.roleFilter == 'pegawai',
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: userProvider.roleFilter == 'pegawai' ? Colors.white : AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => userProvider.setRoleFilter('pegawai'),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: const Text('Admin'),
                      selected: userProvider.roleFilter == 'admin',
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: userProvider.roleFilter == 'admin' ? Colors.white : AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => userProvider.setRoleFilter('admin'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // User List
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => userProvider.fetchUsers(),
              child: userProvider.isLoading && userProvider.users.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : userProvider.users.isEmpty
                      ? const Center(child: Text('Belum ada data pegawai/user.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: userProvider.users.length,
                          itemBuilder: (context, index) {
                            final u = userProvider.users[index];
                            final isUserAdmin = u.isAdmin;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                leading: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: isUserAdmin ? AppColors.adminBadge : AppColors.primary,
                                  child: Text(
                                    u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        u.name,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isUserAdmin ? AppColors.adminBadgeBg : AppColors.primarySubtle,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        u.role.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isUserAdmin ? AppColors.adminBadge : AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '@${u.username} • ${u.email}',
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                    if (u.phone != null && u.phone!.isNotEmpty)
                                      Text(
                                        'HP: ${u.phone}',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      ),
                                    Text(
                                      u.isActive ? 'Status: Aktif' : 'Status: Nonaktif',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: u.isActive ? AppColors.success : AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                      onPressed: () => _showUserFormDialog(user: u),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.error),
                                      onPressed: () => _handleDelete(u),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
