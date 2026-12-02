import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants/app_colors.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/app_snackbar.dart';
import '../home/main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(
      _identifierController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      AppSnackBar.showSuccess(
        context,
        'Selamat datang, ${authProvider.currentUser?.name} (${authProvider.currentUser?.role.toUpperCase()})',
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else {
      AppSnackBar.showError(
        context,
        authProvider.errorMessage ?? 'Gagal masuk. Periksa kembali akun Anda.',
      );
    }
  }

  void _fillDemoCredentials(String username, String password) {
    setState(() {
      _identifierController.text = username;
      _passwordController.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  
                  const SizedBox(height: 20),
                  const Text(
                    'KASIR',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Login Card Container
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Masuk Akun',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Masukkan username/email dan password',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 20),

                        // Username or Email Field
                        CustomTextField(
                          controller: _identifierController,
                          label: 'Username atau Email',
                          hint: 'admin / kasir1',
                          prefixIcon: Icons.person_outline_rounded,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Username atau Email wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password',
                          hint: '••••••••',
                          obscureText: _obscurePassword,
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // Login Button
                        CustomButton(
                          text: 'Sign In',
                          isLoading: authProvider.isLoading,
                          onPressed: _handleLogin,
                          icon: Icons.login_rounded,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Quick Demo Pill Buttons
                  // Container(
                  //   padding: const EdgeInsets.all(14),
                  //   decoration: BoxDecoration(
                  //     color: AppColors.surfaceMuted,
                  //     borderRadius: BorderRadius.circular(14),
                  //     border: Border.all(color: AppColors.border),
                  //   ),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       const Row(
                  //         children: [
                  //           Icon(Icons.touch_app_outlined, size: 14, color: AppColors.textSecondary),
                  //           SizedBox(width: 6),
                  //           Text(
                  //             'Quick Demo Login (1-Tap):',
                  //             style: TextStyle(
                  //               fontSize: 11,
                  //               fontWeight: FontWeight.bold,
                  //               color: AppColors.textSecondary,
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //       const SizedBox(height: 10),
                  //       Row(
                  //         children: [
                  //           Expanded(
                  //             child: InkWell(
                  //               onTap: () => _fillDemoCredentials('admin', 'admin123'),
                  //               borderRadius: BorderRadius.circular(8),
                  //               child: Container(
                  //                 padding: const EdgeInsets.symmetric(vertical: 9),
                  //                 decoration: BoxDecoration(
                  //                   color: Colors.white,
                  //                   borderRadius: BorderRadius.circular(8),
                  //                   border: Border.all(color: AppColors.adminBadge.withValues(alpha: 0.4)),
                  //                 ),
                  //                 child: const Row(
                  //                   mainAxisAlignment: MainAxisAlignment.center,
                  //                   children: [
                  //                     Icon(Icons.shield_outlined, size: 14, color: AppColors.adminBadge),
                  //                     SizedBox(width: 4),
                  //                     Text(
                  //                       'Admin (admin123)',
                  //                       style: TextStyle(
                  //                         fontSize: 11,
                  //                         fontWeight: FontWeight.bold,
                  //                         color: AppColors.adminBadge,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ),
                  //           ),
                  //           const SizedBox(width: 8),
                  //           Expanded(
                  //             child: InkWell(
                  //               onTap: () => _fillDemoCredentials('kasir1', 'kasir123'),
                  //               borderRadius: BorderRadius.circular(8),
                  //               child: Container(
                  //                 padding: const EdgeInsets.symmetric(vertical: 9),
                  //                 decoration: BoxDecoration(
                  //                   color: Colors.white,
                  //                   borderRadius: BorderRadius.circular(8),
                  //                   border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                  //                 ),
                  //                 child: const Row(
                  //                   mainAxisAlignment: MainAxisAlignment.center,
                  //                   children: [
                  //                     Icon(Icons.badge_outlined, size: 14, color: AppColors.primary),
                  //                     SizedBox(width: 4),
                  //                     Text(
                  //                       'Cashier (kasir123)',
                  //                       style: TextStyle(
                  //                         fontSize: 11,
                  //                         fontWeight: FontWeight.bold,
                  //                         color: AppColors.primary,
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
