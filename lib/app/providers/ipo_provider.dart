import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/ipo.dart';
import '../../services/ipo_repository.dart';
import '../../mock/mock_ipo_repository.dart';

final ipoRepositoryProvider = Provider<IPORepository>((ref) {
  return MockIPORepository();
});

final ipoListProvider = FutureProvider<List<IPO>>((ref) async {
  return ref.watch(ipoRepositoryProvider).getIPOs();
});

final ipoByIdProvider = FutureProvider.family<IPO?, String>((ref, id) async {
  return ref.watch(ipoRepositoryProvider).getIPOById(id);
});
