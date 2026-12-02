import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

class CategoryProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get(ApiConstants.categories);
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        final List list = res.data['data'];
        _categories = list.map((item) => CategoryModel.fromJson(item)).toList();
      } else {
        _errorMessage = res.message;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat kategori: $e';
    }
    notifyListeners();
  }

  Future<bool> createCategory(String name, String? description) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(ApiConstants.categories, {
        'name': name.trim(),
        'description': description?.trim(),
      });

      _isLoading = false;
      if (res.isSuccess) {
        await fetchCategories();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menambah kategori: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCategory(int id, String name, String? description) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.put(ApiConstants.categoryDetail(id), {
        'name': name.trim(),
        'description': description?.trim(),
      });

      _isLoading = false;
      if (res.isSuccess) {
        await fetchCategories();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memperbarui kategori: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.delete(ApiConstants.categoryDetail(id));
      _isLoading = false;

      if (res.isSuccess) {
        await fetchCategories();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menghapus kategori: $e';
      notifyListeners();
      return false;
    }
  }
}
