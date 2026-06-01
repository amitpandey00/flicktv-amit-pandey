import '../entities/wallet_feature.dart';
import '../repositories/wallet_repository.dart';

class GetWalletFeatures {
  final WalletRepository _repository;

  const GetWalletFeatures(this._repository);

  Future<List<WalletFeature>> call() => _repository.getFeatures();
}
