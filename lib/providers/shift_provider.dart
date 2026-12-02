import 'package:flutter/material.dart';
import '../models/shift_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

class ShiftProvider extends ChangeNotifier {
  ShiftModel? _currentShift;
  bool _hasActiveShift = false;
  List<ShiftModel> _shiftHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  ShiftModel? get currentShift => _currentShift;
  bool get hasActiveShift => _hasActiveShift;
  List<ShiftModel> get shiftHistory => _shiftHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCurrentShift() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get(ApiConstants.shiftCurrent);
      _isLoading = false;

      if (res.isSuccess && res.data != null) {
        _hasActiveShift = res.data['has_active_shift'] == true;
        if (_hasActiveShift && res.data['data'] != null) {
          _currentShift = ShiftModel.fromJson(res.data['data']);
        } else {
          _currentShift = null;
        }
      } else {
        _hasActiveShift = false;
        _currentShift = null;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat status shift: $e';
    }
    notifyListeners();
  }

  Future<bool> openShift({required double startingCash, String? shiftPin}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(ApiConstants.shiftOpen, {
        'starting_cash': startingCash,
        if (shiftPin != null && shiftPin.isNotEmpty) 'shift_pin': shiftPin,
      });

      _isLoading = false;

      if (res.isSuccess) {
        await fetchCurrentShift();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal membuka shift: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> closeShift({
    required double actualCash,
    String? shiftPin,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(ApiConstants.shiftClose, {
        'actual_cash': actualCash,
        if (shiftPin != null && shiftPin.isNotEmpty) 'shift_pin': shiftPin,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });

      _isLoading = false;

      if (res.isSuccess) {
        _currentShift = null;
        _hasActiveShift = false;
        await fetchCurrentShift();
        return true;
      } else {
        _errorMessage = res.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal menutup shift: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchShiftHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.get(ApiConstants.shifts);
      _isLoading = false;

      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        final List list = res.data['data'];
        _shiftHistory = list.map((item) => ShiftModel.fromJson(item)).toList();
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat riwayat shift: $e';
    }
    notifyListeners();
  }

  Future<ShiftModel?> fetchShiftById(int id) async {
    try {
      final res = await ApiService.get(ApiConstants.shiftDetail(id));
      if (res.isSuccess && res.data != null && res.data['data'] != null) {
        return ShiftModel.fromJson(res.data['data']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
