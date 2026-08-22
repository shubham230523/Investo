import '../models/ipo.dart';
import '../services/ipo_repository.dart';
import 'mock_data.dart';

class MockIPORepository implements IPORepository {
  @override
  Future<List<IPO>> getIPOs() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return MockData.ipos;
  }

  @override
  Future<IPO?> getIPOById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return MockData.ipos.firstWhere((ipo) => ipo.id == id);
    } catch (e) {
      return null;
    }
  }
}
