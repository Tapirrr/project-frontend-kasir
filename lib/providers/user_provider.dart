import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

class UserProvider extends ChangeNotifier {
  List<UserModel> _users = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _roleFilter;
  String _searchQuery = '';

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get roleFilter => _roleFilter;
  String get searchQuery => _searchQuery;

  void setRoleFilter(String? role) {
    _roleFilter = role;
    fetchUsers();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, String> queryParams = {};
      if (_roleFilter != null && _roleFilter!.isNotEmpty) {
        queryParams['role'] = _roleFilter!;
      }
      if (_searchQuery.trim().isNotEmpty) {
        queryParams['search'] = _searchQuery.trim();
      }

      final res = await ApiService.get(ApiConstants.users, queryParams: queryParams);
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        final List list = res.data['data'];
        _users = list.map((item) => UserModel.fromJson(item)).toList();
      } else {
        _errorMessage = res.message;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat daftar pegawai: $e';
    }
    notifyListeners();
  }

  Future<bool> createUser({
    required String name,
    required String username,
    required String email,
    required String password,
    String role = 'pegawai',
    String? phone,
    String? pin,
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
        if (pin != null && pin.trim().isNotEmpty) 'pin': pin.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      };

      final res = await ApiService.post(ApiConstants.users, payload);

      _isLoading = false;

      if (res.isSuccess) {
        await fetchUsers();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal membuat akun pegawai: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUser({
    required int id,
    String? name,
    String? username,
    String? email,
    String? password,
    String? pin,
    String? role,
    String? phone,
    bool? isActive,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> body = {};
      if (name != null) body['name'] = name.trim();
      if (username != null) body['username'] = username.trim();
      if (email != null) body['email'] = email.trim();
      if (password != null && password.isNotEmpty) body['password'] = password;
      if (pin != null && pin.trim().isNotEmpty) body['pin'] = pin.trim();
      if (role != null) body['role'] = role;
      if (phone != null) body['phone'] = phone.trim();
      if (isActive != null) body['is_active'] = isActive;

      final res = await ApiService.put(ApiConstants.userDetail(id), body);
      _isLoading = false;

      if (res.isSuccess) {
        await fetchUsers();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memperbarui akun pegawai: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.delete(ApiConstants.userDetail(id));
      _isLoading = false;

      if (res.isSuccess) {
        await fetchUsers();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menghapus pegawai: $e';
      notifyListeners();
      return false;
    }
  }
}
