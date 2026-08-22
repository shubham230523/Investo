import '../models/mutual_fund.dart';
import '../services/mutual_fund_repository.dart';
import 'mock_data.dart';

class MockMutualFundRepository implements MutualFundRepository {
  @override
  Future<List<MutualFund>> getMutualFunds() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return MockData.mutualFunds;
  }

  @override
  Future<MutualFund?> getMutualFundById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return MockData.mutualFunds.firstWhere((fund) => fund.id == id);
    } catch (e) {
      return null;
    }
  }
}
