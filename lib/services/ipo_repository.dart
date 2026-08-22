import '../models/ipo.dart';

abstract class IPORepository {
  Future<List<IPO>> getIPOs();
  Future<IPO?> getIPOById(String id);
}
