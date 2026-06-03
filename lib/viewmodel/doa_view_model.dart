import 'package:flutter/material.dart';
import '../model/doa_model.dart';
import '../repository/doa_repository.dart';

class DoaViewModel extends ChangeNotifier {
  final DoaRepository _repository = DoaRepository();

  List<DoaModel> _doaList = [];
  List<DoaModel> _filteredDoaList = [];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<DoaModel> get doaList => _filteredDoaList.isEmpty && _doaList.isNotEmpty
      ? _doaList
      : _filteredDoaList;

  /// ambil semua doa
  Future<void> fetchDoa() async {
    _isLoading = true;
    _errorMessage = null;
    _filteredDoaList.clear();
    notifyListeners();

    try {
      _doaList = await _repository.getAllDoa();
    } catch (e) {
      _errorMessage = 'Gagal memuat data doa: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// cari doa berdasarkan judul
  void searchDoa(String keyword) {
    if (keyword.trim().isEmpty) {
      _filteredDoaList = List.from(_doaList);
    } else {
      _filteredDoaList = _doaList
          .where((doa) =>
              doa.doa.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  /// ambil doa by id
  DoaModel? getDoaById(String id) {
    try {
      return _doaList.firstWhere((doa) => doa.id == id);
    } catch (e) {
      return null;
    }
  }
}
