class JenisHewan {
  final int idJenis;
  final String namaJenis;

  const JenisHewan({
    required this.idJenis, required this.namaJenis
  });

  Map <String, dynamic> toMap() =>{
      'id_jenis': idJenis,
      'nama_jenis': namaJenis
  };

  factory JenisHewan.fromMap(Map<String, dynamic> map) => JenisHewan(
    idJenis: map['id_jenis'] as int,
    namaJenis: map['nama_jenis'] as String,
  );
}