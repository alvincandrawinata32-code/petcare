class JenisHewan {
  final int idJenis;
  final String namaJenis;

  const JenisHewan({
    required this.idJenis, required this.namaJenis
  });

  Map <String, dynamic> toMap() =>{
      'idJenis': idJenis,
      'namaJenis': namaJenis
  };

  factory JenisHewan.fromMap(Map<String, dynamic> map) => JenisHewan(
    idJenis: map['idJenis'] as int,
    namaJenis: map['namaJenis'] as String,
  );
}