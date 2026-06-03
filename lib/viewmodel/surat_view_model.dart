import 'package:flutter/material.dart';
import '../model/surat_model.dart';
import '../repository/surat_repository.dart';

class SuratViewModel extends ChangeNotifier {
  final SuratRepository _repository;
  SuratViewModel(this._repository);

  List<SuratModel> _suratList = [];
  List<SuratModel> _filteredSuratList = [];
  SuratDetailModel? _currentSuratDetail;

  bool _isLoadingList = false;
  bool _isLoadingDetail = false;
  String? _errorList;
  String? _errorDetail;

  // Audio simulation state
  int? _playingVerseNomor;
  bool _isFullAudioPlaying = false;
  String? _currentAudioUrl;

  List<SuratModel> get suratList => _filteredSuratList.isEmpty && _suratList.isNotEmpty
      ? _suratList
      : _filteredSuratList;
  
  List<SuratModel> get rawSuratList => _suratList;
  SuratDetailModel? get currentSuratDetail => _currentSuratDetail;

  bool get isLoadingList => _isLoadingList;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get errorList => _errorList;
  String? get errorDetail => _errorDetail;

  int? get playingVerseNomor => _playingVerseNomor;
  bool get isFullAudioPlaying => _isFullAudioPlaying;
  String? get currentAudioUrl => _currentAudioUrl;

  /// Fetch list of all surahs
  Future<void> fetchSuratList() async {
    _isLoadingList = true;
    _errorList = null;
    notifyListeners();

    try {
      _suratList = await _repository.getSuratList();
      _filteredSuratList = List.from(_suratList);
    } catch (e) {
      _errorList = e.toString();
    } finally {
      _isLoadingList = false;
      notifyListeners();
    }
  }

  /// Fetch detailed surah (verses)
  Future<void> fetchSuratDetail(int nomor) async {
    _isLoadingDetail = true;
    _errorDetail = null;
    _currentSuratDetail = null;
    // reset audio state
    _playingVerseNomor = null;
    _isFullAudioPlaying = false;
    _currentAudioUrl = null;
    notifyListeners();

    try {
      _currentSuratDetail = await _repository.getSuratDetail(nomor);
    } catch (e) {
      _errorDetail = e.toString();
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  /// Search surahs
  void searchSurat(String query) {
    if (query.trim().isEmpty) {
      _filteredSuratList = List.from(_suratList);
    } else {
      _filteredSuratList = _suratList
          .where((surat) =>
              surat.namaLatin.toLowerCase().contains(query.toLowerCase()) ||
              surat.arti.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  /// Toggle audio play for a single verse (simulated)
  void toggleVerseAudio(int verseNomor, String audioUrl) {
    if (_playingVerseNomor == verseNomor) {
      _playingVerseNomor = null;
      _currentAudioUrl = null;
    } else {
      _isFullAudioPlaying = false; // stop full audio if active
      _playingVerseNomor = verseNomor;
      _currentAudioUrl = audioUrl;
    }
    notifyListeners();
  }

  /// Toggle full surah audio play (simulated)
  void toggleFullSurahAudio(String audioUrl) {
    if (_isFullAudioPlaying) {
      _isFullAudioPlaying = false;
      _currentAudioUrl = null;
    } else {
      _playingVerseNomor = null; // stop single verse if active
      _isFullAudioPlaying = true;
      _currentAudioUrl = audioUrl;
    }
    notifyListeners();
  }

  /// Stop any active audio
  void stopAudio() {
    _playingVerseNomor = null;
    _isFullAudioPlaying = false;
    _currentAudioUrl = null;
    notifyListeners();
  }
}
