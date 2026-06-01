import '../../domain/entities/wallet_feature.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../models/wallet_feature_model.dart';

class WalletRepositoryImpl implements WalletRepository {
  const WalletRepositoryImpl();

  @override
  Future<List<WalletFeature>> getFeatures() async {
    await Future.delayed(const Duration(milliseconds: 350));
    return const [
      WalletFeatureModel(
        type: WalletFeatureType.singleTapPayments,
        title: 'Single tap payments',
        subtitle: 'Enjoy seamless payments without the wait for OTPs',
      ),
      WalletFeatureModel(
        type: WalletFeatureType.zeroFailures,
        title: 'Zero failures',
        subtitle: 'Zero payment failures ensure you never miss an order',
      ),
      WalletFeatureModel(
        type: WalletFeatureType.realtimeRefunds,
        title: 'Real-time refunds',
        subtitle:
            'No need to wait for refunds. Blinkit Money refunds are instant!',
      ),
    ];
  }
}
