class JadwalPerawatan {
  final int? idJadwal;
  final int idHewan;
  final String jenisPerawatan;
  final DateTime tanggal;
  final String? catatan;
  final bool selesai;

  const JadwalPerawatan({
    this.idJadwal, required this.idHewan, required this.jenisPerawatan, required this.tanggal, this. catatan, this.selesai = false,
  });

  JadwalPerawatan copyWith({int? idJadwal}) => JadwalPerawatan(
    idJadwal: idJadwal ?? this.idJadwal,
    idHewan: idHewan,
    jenisPerawatan: jenisPerawatan,
    tanggal: tanggal,
    catatan: catatan,
    selesai: selesai,
  );

  Map<String, dynamic> toMap() => {
    if (idJadwal != null) 'id_jadwal': idJadwal,
    'id_hewan': idHewan,
    'jenis_perawatan': jenisPerawatan,
    'tanggal': tanggal.toIso8601String().substring(0, 10),
    'catatan': catatan,
    'selesai': selesai ? 1 : 0,
   };

   factory JadwalPerawatan.fromMap(Map<String, dynamic> map) => JadwalPerawatan(
    idJadwal: map['id_jadwal'] as int?,
    idHewan: map['id_hewan'] as int,
    jenisPerawatan: map['jenis_perawatan'] as String,
    tanggal: DateTime.parse(map['tanggal']) as DateTime,
    catatan: map['catatan'] as String?,
    selesai: map['selesai'] as int == 1,
   );
}