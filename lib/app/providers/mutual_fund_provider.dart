import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/mutual_fund.dart';
import '../../services/mutual_fund_repository.dart';
import '../../mock/mock_mutual_fund_repository.dart';

final mutualFundRepositoryProvider = Provider<MutualFundRepository>((ref) {
  return MockMutualFundRepository();
});

final mutualFundListProvider = FutureProvider<List<MutualFund>>((ref) async {
  return ref.watch(mutualFundRepositoryProvider).getMutualFunds();
});

final mutualFundByIdProvider = FutureProvider.family<MutualFund?, String>((ref, id) async {
  return ref.watch(mutualFundRepositoryProvider).getMutualFundById(id);
});
