import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../constants/api_constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _currentUser != null;

  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isPegawai => _currentUser?.isPegawai ?? false;

  AuthProvider() {
    loadUserFromStorage();
  }

  Future<void> loadUserFromStorage() async {
    _token = await StorageService.getToken();
    _currentUser = await StorageService.getUser();
    notifyListeners();

    // Verify profile with server if token exists
    if (_token != null) {
      await fetchProfile();
    }
  }

  Future<bool> login(String identifier, String secret) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(ApiConstants.login, {
        'usernameOrEmail': identifier.trim(),
        'password': secret.trim(),
      });

      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        final data = res.data['data'];
        _token = data['token'];
        _currentUser = UserModel.fromJson(data['user']);

        if (_token != null && _currentUser != null) {
          await StorageService.saveToken(_token!);
          await StorageService.saveUser(_currentUser!);
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Terjadi kesalahan saat login: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
    String role = 'pegawai',
    String? phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = {
        'name': name.trim(),
        'username': username.trim(),
        'email': email.trim(),
        'password': password,
        'role': role,
        'phone': phone?.trim(),
      };

      // Call API /api/users
      final res = await ApiService.post(ApiConstants.users, payload);

      _isLoading = false;

      if (res.isSuccess) {
        notifyListeners();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal mendaftar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchProfile() async {
    try {
      final res = await ApiService.get(ApiConstants.me);
      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        _currentUser = UserModel.fromJson(res.data['data']);
        await StorageService.saveUser(_currentUser!);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await ApiService.post(ApiConstants.logout, {});
    } catch (_) {}

    await StorageService.clearAuth();
    _token = null;
    _currentUser = null;
    _isLoading = false;
    notifyListeners();
  }
}
