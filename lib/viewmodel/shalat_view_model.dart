import 'package:flutter/foundation.dart';

import '../model/shalat_schedule_response.dart';
import '../model/city_model.dart';
import '../repository/shalat_repository.dart';

class ShalatViewModel extends ChangeNotifier {
  final ShalatRepository _repo;
  ShalatViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<ShalatDaySchedule> _schedules = [];

  int _selectedCityId = 1206; // Default Cianjur
  String _selectedCityName = 'KAB. CIANJUR';
  String _selectedDaerahName = 'JAWA BARAT';
  int _selectedYear = 2025; // Default 2025
  int _selectedMonth = 1; // Default Januari

  List<CityModel> _searchedCities = [];
  bool _isSearchingCities = false;
  String? _cityError;

  ShalatDaySchedule? _selectedDaySchedule;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ShalatDaySchedule> get schedules => _schedules;

  int get selectedCityId => _selectedCityId;
  String get selectedCityName => _selectedCityName;
  String get selectedDaerahName => _selectedDaerahName;
  int get selectedYear => _selectedYear;
  int get selectedMonth => _selectedMonth;

  List<CityModel> get searchedCities => _searchedCities;
  bool get isSearchingCities => _isSearchingCities;
  String? get cityError => _cityError;

  ShalatDaySchedule? get selectedDaySchedule => _selectedDaySchedule;

  /// Ambil jadwal bulanan berdasarkan filter saat ini atau parameter
  Future<void> fetchMonthlySchedule({
    int? cityId,
    int? year,
    int? month,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final targetCityId = cityId ?? _selectedCityId;
    final targetYear = year ?? _selectedYear;
    final targetMonth = month ?? _selectedMonth;

    try {
      final res = await _repo.getMonthlySchedule(
        cityId: targetCityId,
        year: targetYear,
        month: targetMonth,
      );
      _schedules = res.schedules;
      _selectedCityId = targetCityId;
      _selectedYear = targetYear;
      _selectedMonth = targetMonth;
      _selectedCityName = res.lokasi;
      _selectedDaerahName = res.daerah;
    } catch (e) {
      _error = e.toString();
      _schedules = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cari kota berdasarkan kata kunci
  Future<void> searchCities(String keyword) async {
    if (keyword.trim().isEmpty) {
      _searchedCities = [];
      notifyListeners();
      return;
    }

    _isSearchingCities = true;
    _cityError = null;
    notifyListeners();

    try {
      _searchedCities = await _repo.searchCity(keyword);
    } catch (e) {
      _cityError = e.toString();
      _searchedCities = [];
    } finally {
      _isSearchingCities = false;
      notifyListeners();
    }
  }

  /// Pilih kota dan langsung panggil fetch schedule
  Future<void> selectCity(CityModel city) async {
    final parsedId = int.tryParse(city.id);
    if (parsedId != null) {
      _selectedCityId = parsedId;
      _selectedCityName = city.lokasi;
      _searchedCities = []; // Reset list pencarian setelah dipilih
      notifyListeners();
      await fetchMonthlySchedule(cityId: parsedId);
    }
  }

  /// Ubah bulan
  Future<void> changeMonth(int month) async {
    _selectedMonth = month;
    notifyListeners();
    await fetchMonthlySchedule(month: month);
  }

  /// Ubah tahun
  Future<void> changeYear(int year) async {
    _selectedYear = year;
    notifyListeners();
    await fetchMonthlySchedule(year: year);
  }

  /// Pilih jadwal hari tertentu untuk detail
  void selectDaySchedule(ShalatDaySchedule schedule) {
    _selectedDaySchedule = schedule;
    notifyListeners();
  }

  /// Cari jadwal hari ini jika ada
  ShalatDaySchedule? getTodaySchedule(int day) {
    try {
      return _schedules.firstWhere((s) {
        // format s.tanggal: "Rabu, 01/01/2025" atau "2025-01-01"
        // kita bisa cek dari date: "2025-01-01"
        final parts = s.date.split('-');
        if (parts.length == 3) {
          return int.parse(parts[2]) == day;
        }
        return false;
      });
    } catch (_) {
      return null;
    }
  }
}