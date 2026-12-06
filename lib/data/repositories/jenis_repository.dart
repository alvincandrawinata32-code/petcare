import '../../models/jenis_hewan.dart';

abstract class JenisRepository {
  Future<List<JenisHewan>> getAllJenis();
}