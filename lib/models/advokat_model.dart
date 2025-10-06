class Advokat {
  final String id;
  final String nama;
  final String foto;
  final String wilayahPraktik;
  final String kota;
  final String deskripsi;
  final int pengalaman; // tahun
  final List<String> bidangKeahlian;
  final Statistik statistik;
  final RiwayatPerkara riwayat;

  Advokat({
    required this.id,
    required this.nama,
    required this.foto,
    required this.wilayahPraktik,
    required this.kota,
    required this.deskripsi,
    required this.pengalaman,
    required this.bidangKeahlian,
    required this.statistik,
    required this.riwayat,
  });

  factory Advokat.fromJson(Map<String, dynamic> json) {
    return Advokat(
      id: json['id'],
      nama: json['nama'],
      foto: json['foto'],
      wilayahPraktik: json['wilayah_praktik'],
      kota: json['kota'],
      deskripsi: json['deskripsi'],
      pengalaman: json['pengalaman'],
      bidangKeahlian: List<String>.from(json['bidang_keahlian']),
      statistik: Statistik.fromJson(json['statistik']),
      riwayat: RiwayatPerkara.fromJson(json['riwayat']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'foto': foto,
      'wilayah_praktik': wilayahPraktik,
      'kota': kota,
      'deskripsi': deskripsi,
      'pengalaman': pengalaman,
      'bidang_keahlian': bidangKeahlian,
      'statistik': statistik.toJson(),
      'riwayat': riwayat.toJson(),
    };
  }
}

class Statistik {
  final int jumlahKasus;
  final int kasusSelesai;
  final int kasusMenunggu;
  final int kasusMenang;
  final int kasusKalah;
  final double winRate;
  final List<DataBulanan> dataBulanan;

  Statistik({
    required this.jumlahKasus,
    required this.kasusSelesai,
    required this.kasusMenunggu,
    required this.kasusMenang,
    required this.kasusKalah,
    required this.winRate,
    required this.dataBulanan,
  });

  factory Statistik.fromJson(Map<String, dynamic> json) {
    return Statistik(
      jumlahKasus: json['jumlah_kasus'],
      kasusSelesai: json['kasus_selesai'],
      kasusMenunggu: json['kasus_menunggu'],
      kasusMenang: json['kasus_menang'],
      kasusKalah: json['kasus_kalah'],
      winRate: json['win_rate'].toDouble(),
      dataBulanan: (json['data_bulanan'] as List)
          .map((e) => DataBulanan.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jumlah_kasus': jumlahKasus,
      'kasus_selesai': kasusSelesai,
      'kasus_menunggu': kasusMenunggu,
      'kasus_menang': kasusMenang,
      'kasus_kalah': kasusKalah,
      'win_rate': winRate,
      'data_bulanan': dataBulanan.map((e) => e.toJson()).toList(),
    };
  }
}

class DataBulanan {
  final String bulan;
  final int jumlahKasus;
  final int kasusSelesai;

  DataBulanan({
    required this.bulan,
    required this.jumlahKasus,
    required this.kasusSelesai,
  });

  factory DataBulanan.fromJson(Map<String, dynamic> json) {
    return DataBulanan(
      bulan: json['bulan'],
      jumlahKasus: json['jumlah_kasus'],
      kasusSelesai: json['kasus_selesai'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bulan': bulan,
      'jumlah_kasus': jumlahKasus,
      'kasus_selesai': kasusSelesai,
    };
  }
}

class RiwayatPerkara {
  final List<Perkara> perkaraSelesai;
  final List<Perkara> perkaraBerjalan;

  RiwayatPerkara({
    required this.perkaraSelesai,
    required this.perkaraBerjalan,
  });

  factory RiwayatPerkara.fromJson(Map<String, dynamic> json) {
    return RiwayatPerkara(
      perkaraSelesai: (json['perkara_selesai'] as List)
          .map((e) => Perkara.fromJson(e))
          .toList(),
      perkaraBerjalan: (json['perkara_berjalan'] as List)
          .map((e) => Perkara.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'perkara_selesai': perkaraSelesai.map((e) => e.toJson()).toList(),
      'perkara_berjalan': perkaraBerjalan.map((e) => e.toJson()).toList(),
    };
  }
}

class Perkara {
  final String nomorPerkara;
  final String judulPerkara;
  final String jenisHukum;
  final String tahun;
  final String status; // Menang, Kalah, Berjalan
  final String deskripsi;

  Perkara({
    required this.nomorPerkara,
    required this.judulPerkara,
    required this.jenisHukum,
    required this.tahun,
    required this.status,
    required this.deskripsi,
  });

  factory Perkara.fromJson(Map<String, dynamic> json) {
    return Perkara(
      nomorPerkara: json['nomor_perkara'],
      judulPerkara: json['judul_perkara'],
      jenisHukum: json['jenis_hukum'],
      tahun: json['tahun'],
      status: json['status'],
      deskripsi: json['deskripsi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nomor_perkara': nomorPerkara,
      'judul_perkara': judulPerkara,
      'jenis_hukum': jenisHukum,
      'tahun': tahun,
      'status': status,
      'deskripsi': deskripsi,
    };
  }
}