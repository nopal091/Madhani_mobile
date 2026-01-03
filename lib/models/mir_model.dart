class MirModel {
  final int? id;
  final int? idUser;
  final int? idUnit;
  final String? namaUnit;
  final String? modelUnit;
  final String? namaType;
  final String? namaJenis;
  final String? namaUser;
  final String? tanggal;
  final int? hourMeter;
  final String? shift;
  final String? bahasa;
  final String? status;
  final String? createdAt;

  final List<MirKategori>? kategori;

  MirModel({
    this.id,
    this.idUser,
    this.idUnit,
    this.namaUnit = '-',
    this.modelUnit = '-',
    this.namaType = '-',
    this.namaJenis = '-',
    this.namaUser = '-',
    this.tanggal,
    this.hourMeter,
    this.shift,
    this.bahasa,
    this.status,
    this.kategori,
    this.createdAt,
  });

  factory MirModel.fromJson(Map<String, dynamic> json) {
    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    List<MirKategori>? kategoriList;
    if (json['kategori'] != null) {
      kategoriList = (json['kategori'] as List)
          .map((e) => MirKategori.fromJson(e))
          .toList();
    }

    return MirModel(
      id: parseInt(json['id']),
      idUser: parseInt(json['id_user']),
      idUnit: parseInt(json['id_unit']),
      namaUnit: json['nama_unit']?.toString() ?? '-',
      modelUnit: json['model_unit']?.toString() ?? '-',
      namaType: json['nama_type']?.toString() ?? '-',
      namaJenis: json['nama_jenis']?.toString() ?? '-',
      namaUser: json['nama_user']?.toString() ?? '-',
      tanggal: json['tanggal']?.toString(),
      hourMeter: parseInt(json['hour_meter']),
      shift: json['shift']?.toString(),
      bahasa: json['bahasa']?.toString(),
      status: json['status']?.toString(),
      kategori: kategoriList,
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'id_user': idUser,
    'id_unit': idUnit,
    'nama_unit': namaUnit,
    'model_unit': modelUnit,
    'nama_type': namaType,
    'nama_jenis': namaJenis,
    'nama_user': namaUser,
    'tanggal': tanggal,
    'hour_meter': hourMeter,
    'shift': shift,
    'bahasa': bahasa,
    'status': status,
    'kategori': kategori?.map((e) => e.toJson()).toList(),
    'created_at': createdAt,
  };
}

class MirKategori {
  final int id;
  final String namaKategori;
  final int jumlahPertanyaan;
  final int totalPertanyaan;
  final List<Map<String, dynamic>>? pertanyaan; // <-- tambahan

  MirKategori({
    required this.id,
    required this.namaKategori,
    required this.jumlahPertanyaan,
    required this.totalPertanyaan,
    this.pertanyaan,
  });

  factory MirKategori.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>>? pertanyaanList;
    if (json['pertanyaan'] != null && json['pertanyaan'] is List) {
      pertanyaanList = (json['pertanyaan'] as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return MirKategori(
      id: json['id'] ?? 0,
      namaKategori: json['nama_kategori'] ?? '-',
      jumlahPertanyaan: json['jumlah_pertanyaan'] ?? 0,
      totalPertanyaan: json['jumlah_pertanyaan'] ?? 0,
      pertanyaan: pertanyaanList,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama_kategori': namaKategori,
    'jumlah_pertanyaan': jumlahPertanyaan,
    'total_pertanyaan': totalPertanyaan,
    'pertanyaan': pertanyaan,
  };
}

class MirJawaban {
  final int? idPertanyaan;
  final String? jawaban;
  final String? keterangan;
  final String? rating;
  final String? foto;

  MirJawaban({
    this.idPertanyaan,
    this.jawaban,
    this.keterangan,
    this.rating,
    this.foto,
  });

  factory MirJawaban.fromJson(Map<String, dynamic> json) => MirJawaban(
    idPertanyaan: json['id_pertanyaan'],
    jawaban: json['jawaban'],
    keterangan: json['keterangan'],
    rating: json['rating'],
    foto: json['foto'],
  );

  Map<String, dynamic> toJson() => {
    'id_pertanyaan': idPertanyaan,
    'jawaban': jawaban,
    'keterangan': keterangan,
    'rating': rating,
    'foto': foto,
  };
}
