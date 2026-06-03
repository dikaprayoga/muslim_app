class SuratModel {
  final int nomor;
  final String nama;
  final String namaLatin;
  final int jumlahAyat;
  final String tempatTurun;
  final String arti;
  final String deskripsi;
  final Map<String, dynamic> audioFull;

  SuratModel({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.arti,
    required this.deskripsi,
    required this.audioFull,
  });

  factory SuratModel.fromJson(Map<String, dynamic> json) {
    return SuratModel(
      nomor: json['nomor'] as int,
      nama: json['nama']?.toString() ?? '',
      namaLatin: json['namaLatin']?.toString() ?? '',
      jumlahAyat: json['jumlahAyat'] as int,
      tempatTurun: json['tempatTurun']?.toString() ?? '',
      arti: json['arti']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      audioFull: (json['audioFull'] as Map<String, dynamic>?) ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nomor': nomor,
      'nama': nama,
      'namaLatin': namaLatin,
      'jumlahAyat': jumlahAyat,
      'tempatTurun': tempatTurun,
      'arti': arti,
      'deskripsi': deskripsi,
      'audioFull': audioFull,
    };
  }
}

class AyatModel {
  final int nomorAyat;
  final String teksArab;
  final String teksLatin;
  final String teksIndonesia;
  final Map<String, dynamic> audio;

  AyatModel({
    required this.nomorAyat,
    required this.teksArab,
    required this.teksLatin,
    required this.teksIndonesia,
    required this.audio,
  });

  factory AyatModel.fromJson(Map<String, dynamic> json) {
    return AyatModel(
      nomorAyat: json['nomorAyat'] as int,
      teksArab: json['teksArab']?.toString() ?? '',
      teksLatin: json['teksLatin']?.toString() ?? '',
      teksIndonesia: json['teksIndonesia']?.toString() ?? '',
      audio: (json['audio'] as Map<String, dynamic>?) ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nomorAyat': nomorAyat,
      'teksArab': teksArab,
      'teksLatin': teksLatin,
      'teksIndonesia': teksIndonesia,
      'audio': audio,
    };
  }
}

class SuratDetailModel {
  final int nomor;
  final String nama;
  final String namaLatin;
  final int jumlahAyat;
  final String tempatTurun;
  final String arti;
  final String deskripsi;
  final Map<String, dynamic> audioFull;
  final List<AyatModel> ayat;
  final dynamic suratSelanjutnya;
  final dynamic suratSebelumnya;

  SuratDetailModel({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.arti,
    required this.deskripsi,
    required this.audioFull,
    required this.ayat,
    required this.suratSelanjutnya,
    required this.suratSebelumnya,
  });

  factory SuratDetailModel.fromJson(Map<String, dynamic> json) {
    final listAyat = (json['ayat'] as List?) ?? [];
    return SuratDetailModel(
      nomor: json['nomor'] as int,
      nama: json['nama']?.toString() ?? '',
      namaLatin: json['namaLatin']?.toString() ?? '',
      jumlahAyat: json['jumlahAyat'] as int,
      tempatTurun: json['tempatTurun']?.toString() ?? '',
      arti: json['arti']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      audioFull: (json['audioFull'] as Map<String, dynamic>?) ?? {},
      ayat: listAyat.map((e) => AyatModel.fromJson(e as Map<String, dynamic>)).toList(),
      suratSelanjutnya: json['suratSelanjutnya'],
      suratSebelumnya: json['suratSebelumnya'],
    );
  }
}
