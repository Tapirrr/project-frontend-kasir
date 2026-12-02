import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  String? _errorMessage;

  // Filter & Search states
  int? _selectedCategoryId;
  String _searchQuery = '';
  String _sortOption = 'name_asc';

  List<ProductModel> get products => _products;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  String get sortOption => _sortOption;

  // UMKM Dashboard statistics
  int get totalProducts => _products.length;
  int get activeProductsCount => _products.where((p) => p.isActive).length;
  int get lowStockCount => _products.where((p) => p.isLowStock).length;
  int get outOfStockCount => _products.where((p) => p.isOutOfStock).length;

  void setCategoryFilter(int? categoryId) {
    _selectedCategoryId = categoryId;
    fetchProducts();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchProducts();
  }

  void setSortOption(String sort) {
    _sortOption = sort;
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, String> params = {
        'sort': _sortOption,
      };

      if (_selectedCategoryId != null) {
        params['category_id'] = _selectedCategoryId.toString();
      }

      if (_searchQuery.trim().isNotEmpty) {
        params['search'] = _searchQuery.trim();
      }

      final res = await ApiService.get(ApiConstants.products, queryParams: params);
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        final List list = res.data['data'];
        _products = list.map((item) => ProductModel.fromJson(item)).toList();
      } else {
        _errorMessage = res.message;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat produk: $e';
    }
    notifyListeners();
  }

  Future<ProductModel?> fetchProductById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get(ApiConstants.productDetail(id));
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        _selectedProduct = ProductModel.fromJson(res.data['data']);
        notifyListeners();
        return _selectedProduct;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat detail produk: $e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> createProduct({
    required String name,
    int? categoryId,
    String? sku,
    String? description,
    required double price,
    double costPrice = 0.0,
    int stock = 0,
    bool isActive = true,
    XFile? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, String> fields = {
        'name': name.trim(),
        'price': price.toString(),
        'cost_price': costPrice.toString(),
        'stock': stock.toString(),
        'is_active': isActive ? '1' : '0',
      };

      if (categoryId != null) {
        fields['category_id'] = categoryId.toString();
      }
      if (sku != null && sku.trim().isNotEmpty) {
        fields['sku'] = sku.trim();
      }
      if (description != null && description.trim().isNotEmpty) {
        fields['description'] = description.trim();
      }

      final res = await ApiService.uploadMultipart(
        url: ApiConstants.products,
        method: 'POST',
        fields: fields,
        imageFile: imageFile,
        fileFieldName: 'image',
      );

      _isLoading = false;

      if (res.isSuccess) {
        await fetchProducts();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menambahkan produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct({
    required int id,
    required String name,
    int? categoryId,
    String? sku,
    String? description,
    required double price,
    double costPrice = 0.0,
    int stock = 0,
    bool isActive = true,
    XFile? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, String> fields = {
        'name': name.trim(),
        'price': price.toString(),
        'cost_price': costPrice.toString(),
        'stock': stock.toString(),
        'is_active': isActive ? '1' : '0',
      };

      if (categoryId != null) {
        fields['category_id'] = categoryId.toString();
      }
      if (sku != null && sku.trim().isNotEmpty) {
        fields['sku'] = sku.trim();
      }
      if (description != null) {
        fields['description'] = description.trim();
      }

      final res = await ApiService.uploadMultipart(
        url: ApiConstants.productDetail(id),
        method: 'PUT',
        fields: fields,
        imageFile: imageFile,
        fileFieldName: 'image',
      );

      _isLoading = false;

      if (res.isSuccess) {
        await fetchProducts();
        if (_selectedProduct?.id == id) {
          await fetchProductById(id);
        }
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memperbarui produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.delete(ApiConstants.productDetail(id));
      _isLoading = false;

      if (res.isSuccess) {
        await fetchProducts();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleVisibility(int id, bool isActive) async {
    try {
      final res = await ApiService.patch(ApiConstants.productVisibility(id), {
        'is_active': isActive ? 1 : 0,
      });

      if (res.isSuccess) {
        await fetchProducts();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Gagal mengubah visibilitas: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStock(int id, int stock) async {
    try {
      final res = await ApiService.patch(ApiConstants.productStock(id), {
        'stock': stock,
      });

      if (res.isSuccess) {
        await fetchProducts();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Gagal mengubah stok: $e';
      notifyListeners();
      return false;
    }
  }
}
