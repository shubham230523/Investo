import '../models/mutual_fund.dart';

abstract class MutualFundRepository {
  Future<List<MutualFund>> getMutualFunds();
  Future<MutualFund?> getMutualFundById(String id);
}
