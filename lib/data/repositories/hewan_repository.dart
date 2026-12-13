import '../../models/hewan.dart';

abstract class HewanRepository {
  Future<List<Hewan>> getAllHewan();

  Future<int> insertHewan(Hewan hewan);

  Future<void> updateHewan(Hewan hewan);
  Future<void> deleteHewan(int idHewan);
}