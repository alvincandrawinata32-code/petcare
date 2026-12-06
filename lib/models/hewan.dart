class Hewan {
  final int? idHewan;
  final int idJenis;
  final String nama;
  final String? ras;
  final int usiaBulan;
  final String jenisKelamin;
  final double? berat;
  final String? deskripsi;

  const Hewan({
    this.idHewan,
    required this.idJenis,
    required this.nama,
    this.ras,
    required this.usiaBulan,
    required this.jenisKelamin,
    this.berat,
    this.deskripsi,
  });

  Hewan copyWith({int? idHewan}) => Hewan(
    idHewan: idHewan ?? this.idHewan,
    idJenis: idJenis,
    nama: nama,
    ras: ras,
    usiaBulan: usiaBulan,
    jenisKelamin: jenisKelamin,
    berat: berat,
    deskripsi: deskripsi,
  );

  Map<String, dynamic> toMap() => {
    if (idHewan != null) 'id_hewan': idHewan,
    'id_jenis': idJenis,
    'nama': nama,
    'ras': ras,
    'usia_bulan': usiaBulan,
    'jenis_kelamin': jenisKelamin,
    'berat': berat,
    'deskripsi': deskripsi,
  };

  factory Hewan.fromMap(Map<String, dynamic> map) => Hewan(
    idHewan: map['id_hewan'] as int?,
    idJenis: map['id_jenis'] as int,
    nama: map['nama'] as String,
    ras: map['ras'] as String?,
    usiaBulan: map['usia_bulan'] as int,
    jenisKelamin: map['jenis_kelamin'] as String,
    berat: (map['berat'] as num?)?.toDouble(),
    deskripsi: map['deskripsi'] as String?,
  );
}

class JenisKelamin {
  static const String jantan = 'Jantan';
  static const String betina = 'Betina';
  static const List<String> semua = [jantan, betina];
}
