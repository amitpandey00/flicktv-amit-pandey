import '../entities/wallet_feature.dart';

abstract class WalletRepository {
  Future<List<WalletFeature>> getFeatures();
}
